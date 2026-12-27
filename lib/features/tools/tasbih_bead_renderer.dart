import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'tasbih_bead_styles.dart';

/// Draws beads as lit 3D spheres, so the app ships no bead pictures.
/// Each design is computed once, away from the UI thread, and then reused.
abstract final class BeadImages {
  /// Beads on one string differ slightly, like real stones and wood.
  static const variants = 3;

  static const _strandPx = 192;
  static const _thumbPx = 128;

  static final Map<String, Future<List<ui.Image>>> _cache = {};
  static final Map<String, List<ui.Image>> _ready = {};
  static Future<void> _queue = Future.value();

  static String _key(BeadStyle s, bool thumb) => '${s.id}${thumb ? '_t' : ''}';

  /// Images that are already drawn, or null.
  static List<ui.Image>? ready(BeadStyle style, {bool thumb = false}) =>
      _ready[_key(style, thumb)];

  static Future<List<ui.Image>> load(BeadStyle style, {bool thumb = false}) {
    final key = _key(style, thumb);
    return _cache[key] ??= _enqueue(() async {
      final px = thumb ? _thumbPx : _strandPx;
      final pixels = await compute(_renderAll, (
        style.material.index,
        style.base,
        style.accent,
        px,
        thumb ? 1 : variants,
      ));
      return _ready[key] = [for (final p in pixels) await _decode(p, px)];
    });
  }

  /// One design at a time, so opening the picker does not start 50 isolates.
  static Future<T> _enqueue<T>(Future<T> Function() job) {
    final result = _queue.then((_) => job());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  static Future<ui.Image> _decode(Uint8List rgba, int px) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      px,
      px,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }
}

typedef _Job = (int material, int base, int accent, int px, int count);

List<Uint8List> _renderAll(_Job job) => [
  for (var i = 0; i < job.$5; i++)
    renderBead(BeadMaterial.values[job.$1], job.$2, job.$3, job.$4, variant: i),
];

/// Returns [px] x [px] premultiplied RGBA pixels of one bead.
@visibleForTesting
Uint8List renderBead(
  BeadMaterial material,
  int base,
  int accent,
  int px, {
  int variant = 0,
}) {
  final sphere = _Sphere(material, base, accent, variant);
  // Hard facet edges and thin veins need smoothing; the rest does not.
  return switch (material) {
    BeadMaterial.crystal ||
    BeadMaterial.marble ||
    BeadMaterial.stone => _halve(sphere.render(px * 2), px),
    _ => sphere.render(px),
  };
}

/// Averages every 2 x 2 block of a picture that is 2 * [px] wide.
Uint8List _halve(Uint8List big, int px) {
  final out = Uint8List(px * px * 4);
  final row = px * 8;
  for (var j = 0; j < px; j++) {
    for (var i = 0; i < px; i++) {
      final from = j * 2 * row + i * 8, to = (j * px + i) * 4;
      for (var c = 0; c < 4; c++) {
        final a = from + c;
        out[to + c] =
            (big[a] + big[a + 4] + big[a + row] + big[a + row + 4]) ~/ 4;
      }
    }
  }
  return out;
}

class _Sphere {
  _Sphere(this.material, int base, int accent, int variant)
    : _base = _linear(base),
      _accent = _linear(accent),
      _seed = (base ^ accent) % 97 + variant * 31.7,
      _turn = variant * 1.9 + (base % 13) * 0.2 {
    if (material == BeadMaterial.crystal) _cutFacets();
  }

  final BeadMaterial material;
  final List<double> _base, _accent;
  final double _seed, _turn;
  final List<List<double>> _facets = [];

  // Light from the upper left. The y axis points down.
  static final List<double> _light = _unit(-0.45, -0.62, 0.64);
  static final List<double> _right = _unit(0.64, 0, 0.45);
  static final List<double> _up = _cross(_light, _right);

  // Result of the last _surface() call.
  double _r = 0, _g = 0, _b = 0, _sheen = 0;

  Uint8List render(int px) {
    final out = Uint8List(px * px * 4);
    final radius = px / 2 - 1;
    for (var j = 0; j < px; j++) {
      for (var i = 0; i < px; i++) {
        final x = (i + 0.5 - px / 2) / radius;
        final y = (j + 0.5 - px / 2) / radius;
        final d = math.sqrt(x * x + y * y);
        final cover = ((1 - d) * radius + 0.5).clamp(0.0, 1.0);
        if (cover == 0) continue;
        // Pixels on the rim use the nearest point of the sphere.
        final k = d > 0.998 ? 0.998 / d : 1.0;
        final nx = x * k, ny = y * k;
        _shade(nx, ny, math.sqrt(1 - nx * nx - ny * ny));
        final o = (j * px + i) * 4;
        out[o] = (_srgb(_r) * cover * 255).round();
        out[o + 1] = (_srgb(_g) * cover * 255).round();
        out[o + 2] = (_srgb(_b) * cover * 255).round();
        out[o + 3] = (cover * 255).round();
      }
    }
    return out;
  }

  void _shade(double nx, double ny, double nz) {
    var fx = nx, fy = ny, fz = nz;
    if (material == BeadMaterial.crystal) {
      final f = _nearestFacet(nx, ny, nz);
      // A little of the round normal keeps large facets from looking flat.
      fx = f[0] * 0.88 + nx * 0.12;
      fy = f[1] * 0.88 + ny * 0.12;
      fz = f[2] * 0.88 + nz * 0.12;
    }
    _surface(nx, ny, nz);

    final l = _light;
    final facing = fx * l[0] + fy * l[1] + fz * l[2];
    final diffuse = math.max(0.0, (facing + 0.25) / 1.25);
    final sky = 0.30 - 0.14 * fy;
    final rim = math.pow(1 - nz, 3).toDouble();
    final edge = 0.45 + 0.55 * math.sqrt(nz);

    // Light that passes through and gathers on the side away from the lamp.
    final through = math.max(0.0, nx * 0.42 + ny * 0.68 + nz * 0.60);
    final glow = through * through * through;

    double light, inner;
    switch (material) {
      case BeadMaterial.glass:
        light = 0.22 + 0.34 * diffuse;
        inner = 1.05 * glow;
      case BeadMaterial.crystal:
        // Facets flash bright or dark depending on where they point.
        final flash = 0.5 + 0.5 * math.sin(fx * 9.1 + fy * 7.3 + fz * 5.7);
        light = 0.20 + 0.55 * diffuse + 0.25 * flash;
        inner = 0.75 * glow * flash;
      case BeadMaterial.amber:
        light = 0.36 + 0.50 * diffuse;
        inner = 0.70 * glow;
      case BeadMaterial.metal:
        // Polished metal mirrors a bright sky above a dark ground.
        final horizon = _step(-0.45, 0.40, -(2 * nz * ny));
        light = 0.20 + 0.62 * horizon + 0.35 * diffuse;
        inner = 0.30 * _step(0.25, 0.9, 2 * nz * ny);
      case BeadMaterial.pearl:
        light = sky + 0.68 * diffuse;
        inner = 0.10 * glow;
      default:
        light = sky + 0.80 * diffuse;
        inner = material == BeadMaterial.stone ? 0 : 0.08 * glow;
    }
    light *= edge;

    _r = _r * light + _accent[0] * inner;
    _g = _g * light + _accent[1] * inner;
    _b = _b * light + _accent[2] * inner;

    if (material == BeadMaterial.pearl) {
      // Soft pink to green lustre that changes with the viewing angle.
      final a = nz * 5.2 + nx * 1.4;
      final m = 0.10 * rim + 0.05;
      _r += m * (0.5 + 0.5 * math.sin(a));
      _g += m * (0.5 + 0.5 * math.sin(a + 2.1));
      _b += m * (0.5 + 0.5 * math.sin(a + 4.2));
    }

    final (gloss, tightness, window) = switch (material) {
      BeadMaterial.glass => (0.30, 60.0, 0.95),
      BeadMaterial.crystal => (0.55, 26.0, 0.25),
      BeadMaterial.pearl => (0.42, 14.0, 0.35),
      BeadMaterial.amber => (0.28, 40.0, 0.75),
      BeadMaterial.wood => (0.14, 12.0, 0.10),
      BeadMaterial.metal => (0.55, 30.0, 0.70),
      BeadMaterial.stone => (0.16, 22.0, 0.28),
      _ => (0.22, 34.0, 0.60),
    };

    // Broad shine.
    final hz = l[2] + 1;
    final hl = math.sqrt(l[0] * l[0] + l[1] * l[1] + hz * hz);
    final half = math.max(0.0, (fx * l[0] + fy * l[1] + fz * hz) / hl);
    var shine = gloss * math.pow(half, tightness);

    // Reflection of a soft window, which is what makes a ball look polished.
    final rx = 2 * fz * fx, ry = 2 * fz * fy, rz = 2 * fz * fz - 1;
    if (rx * l[0] + ry * l[1] + rz * l[2] > 0) {
      final u = rx * _right[0] + ry * _right[1] + rz * _right[2];
      final v = rx * _up[0] + ry * _up[1] + rz * _up[2];
      shine += window * _step(0.30, 0.20, u.abs()) * _step(0.38, 0.26, v.abs());
    }
    shine += _sheen;
    final mirror = rim * (window * 0.22 + 0.03);

    if (material == BeadMaterial.metal) {
      _r += shine * _accent[0] + mirror * _base[0];
      _g += shine * _accent[1] + mirror * _base[1];
      _b += shine * _accent[2] + mirror * _base[2];
    } else {
      _r += shine + mirror;
      _g += shine + mirror;
      _b += shine + mirror;
    }
  }

  /// Sets the unlit color of the material at a point on the sphere.
  void _surface(double x, double y, double z) {
    _sheen = 0;
    // Turn each bead on its string (the x axis) so that no two look the same.
    final c = math.cos(_turn), s = math.sin(_turn);
    final py = y * c - z * s, pz = y * s + z * c, px = x;
    double mix;
    var tone = 1.0;
    switch (material) {
      case BeadMaterial.glass || BeadMaterial.crystal || BeadMaterial.metal:
        mix = 0;
      case BeadMaterial.pearl:
        mix = _fbm(px * 1.2, py * 1.2, pz * 1.2);
      case BeadMaterial.amber:
        final cloud = _fbm(px * 1.7, py * 1.7, pz * 1.7);
        mix = _step(0.35, 0.75, cloud) * 0.75;
        // Small trapped bubbles.
        final bubble = _noise(px * 11, py * 11, pz * 11);
        mix += 0.4 * _step(0.80, 0.90, bubble);
      case BeadMaterial.wood:
        // Growth rings around an axis outside the bead, plus fine pores.
        final warp = _fbm(px * 1.3, py * 1.3, pz * 1.3) * 0.8;
        final ry = py + 1.1, rz = pz * 0.9 + 0.4;
        final ring = math.sqrt(ry * ry + rz * rz) * 5.2 + warp * 2.6;
        final w = ring - ring.floorToDouble();
        mix = _step(0.25, 0.95, w) * _step(1.0, 0.95, w) * 0.75;
        tone = 0.86 + 0.28 * _noise(px * 5, py * 34, pz * 34);
      case BeadMaterial.agate:
        final warp = _fbm(px * 1.4, py * 1.4, pz * 1.4);
        final t = py * 2.1 + warp * 4.2;
        final bands = 0.5 + 0.5 * math.sin(t * 4.4);
        final thin = 0.5 + 0.5 * math.sin(t * 15);
        final where = _step(
          0.30,
          0.62,
          _noise(px * 1.5 + 9, py * 1.5, pz * 1.5),
        );
        mix =
            (bands * bands * bands * 0.75 + thin * 0.16) * (0.2 + 0.8 * where);
      case BeadMaterial.tigerEye:
        final warp = _fbm(px * 1.6, py * 1.6, pz * 1.6);
        final fibre = _noise(px * 2.2, py * 15 + warp * 5, pz * 15);
        final band = 0.5 + 0.5 * math.sin(py * 7.5 + warp * 6);
        mix = band * 0.6 + fibre * 0.4;
        // The moving "eye" of light across the fibres.
        final eye = x * 0.9 + y * 0.35 + 0.05;
        _sheen = 0.10 * mix * math.exp(-eye * eye * 14);
      case BeadMaterial.marble:
        final a = _fbm(px * 1.6, py * 1.6, pz * 1.6) - 0.5;
        final b = _fbm(px * 2.9 + 7, py * 2.9, pz * 2.9) - 0.5;
        final vein = 1 - _step(0.0, 0.055, a.abs());
        final hair = 1 - _step(0.0, 0.028, b.abs());
        mix = vein * 0.72 + hair * 0.35;
        tone = 0.88 + 0.24 * _fbm(px * 2 + 3, py * 2, pz * 2);
      case BeadMaterial.stone:
        final fleck = _noise(px * 13, py * 13, pz * 13);
        final crack = (_fbm(px * 2.3, py * 2.3, pz * 2.3) - 0.5).abs();
        mix =
            0.75 * _step(0.70, 0.82, fleck) +
            0.65 * (1 - _step(0.0, 0.030, crack));
        tone = 0.84 + 0.32 * _fbm(px * 4, py * 4, pz * 4);
    }
    mix = mix.clamp(0.0, 1.0);
    _r = (_base[0] + (_accent[0] - _base[0]) * mix) * tone;
    _g = (_base[1] + (_accent[1] - _base[1]) * mix) * tone;
    _b = (_base[2] + (_accent[2] - _base[2]) * mix) * tone;
  }

  /// Evenly spread facet directions (a Fibonacci sphere).
  void _cutFacets() {
    const n = 90;
    final golden = math.pi * (3 - math.sqrt(5));
    for (var i = 0; i < n; i++) {
      final h = 1 - 2 * (i + 0.5) / n;
      final r = math.sqrt(1 - h * h), a = golden * i + _turn;
      _facets.add([r * math.cos(a), h, r * math.sin(a)]);
    }
  }

  List<double> _nearestFacet(double x, double y, double z) {
    var best = -2.0;
    var hit = _facets.first;
    for (final f in _facets) {
      final d = f[0] * x + f[1] * y + f[2] * z;
      if (d > best) {
        best = d;
        hit = f;
      }
    }
    return hit;
  }

  double _fbm(double x, double y, double z) =>
      0.53 * _noise(x, y, z) +
      0.27 * _noise(x * 2.03, y * 2.03, z * 2.03) +
      0.13 * _noise(x * 4.1, y * 4.1, z * 4.1) +
      0.07 * _noise(x * 8.3, y * 8.3, z * 8.3);

  /// Smooth value noise, 0 to 1.
  double _noise(double x, double y, double z) {
    x += _seed + 100;
    y += _seed * 1.7 + 100;
    z += _seed * 2.3 + 100;
    final xi = x.floor(), yi = y.floor(), zi = z.floor();
    final u = _fade(x - xi), v = _fade(y - yi), w = _fade(z - zi);
    double row(int j, int k) {
      final a = _hash(xi, j, k);
      return a + (_hash(xi + 1, j, k) - a) * u;
    }

    double plane(int k) {
      final a = row(yi, k);
      return a + (row(yi + 1, k) - a) * v;
    }

    final a = plane(zi);
    return a + (plane(zi + 1) - a) * w;
  }

  static double _fade(double t) => t * t * (3 - 2 * t);

  // The products stay below 2^53, so web builds draw the same beads.
  static double _hash(int x, int y, int z) {
    var h = (x * 7919 + y * 104729 + z * 1299709) & 0xFFFFFF;
    h = ((h ^ (h >> 11)) * 48271) & 0xFFFFFF;
    h = ((h ^ (h >> 13)) * 69621) & 0xFFFFFF;
    return (h ^ (h >> 9)) / 0xFFFFFF;
  }

  /// Smooth step from 0 at [from] to 1 at [to]. Also works downwards.
  static double _step(double from, double to, double v) =>
      _fade(((v - from) / (to - from)).clamp(0.0, 1.0));

  static List<double> _linear(int rgb) => [
    for (final shift in const [16, 8, 0])
      math.pow(((rgb >> shift) & 0xFF) / 255, 2.2).toDouble(),
  ];

  static double _srgb(double v) =>
      math.pow(v.clamp(0.0, 1.0), 1 / 2.2).toDouble();

  static List<double> _unit(double x, double y, double z) {
    final l = math.sqrt(x * x + y * y + z * z);
    return [x / l, y / l, z / l];
  }

  static List<double> _cross(List<double> a, List<double> b) => _unit(
    a[1] * b[2] - a[2] * b[1],
    a[2] * b[0] - a[0] * b[2],
    a[0] * b[1] - a[1] * b[0],
  );
}
