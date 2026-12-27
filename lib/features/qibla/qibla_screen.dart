import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../prayer/location_sheet.dart';
import '../../core/app_icon.dart';
import '../../core/app_icons.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  bool get _hasCompass =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  bool _wasAligned = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final cs = Theme.of(context).colorScheme;
    final qibla = Qibla(Coordinates(s.location.lat, s.location.lon)).direction;
    final km =
        Geolocator.distanceBetween(
          s.location.lat,
          s.location.lon,
          Qibla.MAKKAH.latitude,
          Qibla.MAKKAH.longitude,
        ) /
        1000;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        Transform.translate(
          offset: const Offset(-24, 0),
          child: PageTitle(
            'Qibla',
            trailing: TextButton.icon(
              onPressed: () => showLocationSheet(context),
              icon: AppIcon(AppIcons.place, size: 16, color: cs.primary),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  s.location.name.split(',').first,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_hasCompass)
          StreamBuilder<CompassEvent>(
            stream: FlutterCompass.events,
            builder: (context, snap) {
              final heading = snap.data?.heading;
              if (snap.hasError ||
                  (snap.connectionState == ConnectionState.active &&
                      heading == null)) {
                return _StaticQibla(
                  qibla: qibla,
                  message: 'Compass sensor not available on this device.',
                );
              }
              if (heading == null)
                return const SizedBox(
                  height: 320,
                  child: Center(child: CircularProgressIndicator()),
                );
              final diff = ((qibla - heading + 540) % 360) - 180; // -180..180
              final aligned = diff.abs() < 3;
              if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
              _wasAligned = aligned;
              return Column(
                children: [
                  _Dial(heading: heading, qibla: qibla, aligned: aligned),
                  const SizedBox(height: 8),
                  Text(
                    aligned
                        ? 'You are facing the Qibla'
                        : (diff > 0
                              ? 'Turn right ${diff.abs().round()}°'
                              : 'Turn left ${diff.abs().round()}°'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: aligned ? cs.primary : cs.onSurface,
                    ),
                  ),
                ],
              );
            },
          )
        else
          _StaticQibla(
            qibla: qibla,
            message: 'A live compass needs a phone with a magnetic sensor.',
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'Qibla bearing',
                value: '${qibla.toStringAsFixed(1)}°',
                sub: 'from true north',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Stat(
                label: 'Distance to Kaaba',
                value: '${km.round()} km',
                sub: 'Makkah',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Keep the phone flat and away from metal or magnets. If the needle drifts, move the phone in a figure-8 to calibrate the compass.',
          style: TextStyle(
            color: cs.onSurface.withValues(alpha: 0.55),
            fontSize: 12.5,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.sub});
  final String label, value, sub;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.6),
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: cs.primary,
              ),
            ),
            Text(
              sub,
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaticQibla extends StatelessWidget {
  const _StaticQibla({required this.qibla, required this.message});
  final double qibla;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Dial(heading: 0, qibla: qibla, aligned: false),
        const SizedBox(height: 8),
        Text(
          'Qibla is ${qibla.toStringAsFixed(0)}° clockwise from North',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(message, textAlign: TextAlign.center),
      ],
    );
  }
}

/// Compass dial: the card rotates against the phone heading; the Kaaba marker sits at the Qibla bearing.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.heading,
    required this.qibla,
    required this.aligned,
  });
  final double heading;
  final double qibla;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = aligned ? cs.primary : Brand.gold;
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -heading * math.pi / 180,
            child: CustomPaint(
              size: Size.infinite,
              painter: _DialPainter(
                qibla: qibla,
                ring: cs.outlineVariant,
                text: cs.onSurface,
                accent: accent,
                fill: Theme.of(context).cardTheme.color ?? cs.surface,
              ),
            ),
          ),
          // Fixed pointer at the top (the direction the phone points).
          Positioned(
            top: 0,
            child: AppIcon(
              AppIcons.arrowDropDownRounded,
              size: 44,
              color: aligned ? cs.primary : cs.onSurface,
            ),
          ),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.qibla,
    required this.ring,
    required this.text,
    required this.accent,
    required this.fill,
  });
  final double qibla;
  final Color ring, text, accent, fill;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 28;
    canvas.drawCircle(c, r, Paint()..color = fill);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (var d = 0; d < 360; d += 10) {
      final a = (d - 90) * math.pi / 180;
      final long = d % 90 == 0;
      final p1 = c + Offset(math.cos(a), math.sin(a)) * (r - (long ? 16 : 8));
      final p2 = c + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = long ? text : ring
          ..strokeWidth = long ? 2.5 : 1.5,
      );
    }
    void label(String t, double deg, Color col) {
      final a = (deg - 90) * math.pi / 180;
      final tp = TextPainter(
        text: TextSpan(
          text: t,
          style: TextStyle(
            color: col,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final o =
          c +
          Offset(math.cos(a), math.sin(a)) * (r + 16) -
          Offset(tp.width / 2, tp.height / 2);
      tp.paint(canvas, o);
    }

    label('N', 0, Colors.redAccent);
    label('E', 90, text);
    label('S', 180, text);
    label('W', 270, text);

    // Qibla needle + Kaaba marker.
    final qa = (qibla - 90) * math.pi / 180;
    final dir = Offset(math.cos(qa), math.sin(qa));
    canvas.drawLine(
      c,
      c + dir * (r - 34),
      Paint()
        ..color = accent
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    final kaaba = c + dir * (r - 52);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: kaaba, width: 30, height: 30),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF111111),
    );
    canvas.drawRect(
      Rect.fromCenter(center: kaaba.translate(0, -6), width: 30, height: 4),
      Paint()..color = Brand.gold,
    );
  }

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.qibla != qibla || o.accent != accent || o.text != text;
}
