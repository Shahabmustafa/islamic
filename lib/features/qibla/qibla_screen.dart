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
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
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
    final text = Theme.of(context).textTheme;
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
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        TabHeader(
          title: 'Qibla',
          locationName: s.location.name.split(',').first,
          onLocationTap: () => showLocationSheet(context),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_hasCompass)
                _liveCompass(qibla)
              else
                _StaticQibla(
                  qibla: qibla,
                  message:
                      'A live compass needs a phone with a magnetic sensor.',
                ),
              const SizedBox(height: Gap.xl),
              const Divider(),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kTouchTarget),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Distance to Makkah', style: text.bodyLarge),
                    ),
                    const SizedBox(width: Gap.md),
                    Text(
                      '${_grouped(km.round())} km',
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              const SizedBox(height: Gap.md),
              Text(
                'Keep the phone flat and away from metal or magnets. If the needle drifts, move the phone in a figure-8 to calibrate the compass.',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _grouped(int n) => n.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  Widget _liveCompass(double qibla) => StreamBuilder<CompassEvent>(
    stream: FlutterCompass.events,
    builder: (context, snap) {
      final heading = snap.data?.heading;
      if (snap.hasError ||
          (snap.connectionState == ConnectionState.active && heading == null)) {
        return _StaticQibla(
          qibla: qibla,
          message: 'Compass sensor not available on this device.',
        );
      }
      if (heading == null) {
        return const SizedBox(
          height: _Dial.maxSize,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final diff = ((qibla - heading + 540) % 360) - 180; // -180..180
      final aligned = diff.abs() < 3;
      if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
      _wasAligned = aligned;
      return Column(
        children: [
          _Dial(heading: heading, qibla: qibla, aligned: aligned),
          const SizedBox(height: Gap.md),
          _Readout(
            title: aligned
                ? 'You are facing the Qibla'
                : diff > 0
                ? 'Turn right ${diff.abs().round()}°'
                : 'Turn left ${diff.abs().round()}°',
            detail: 'Qibla is ${qibla.round()}° from true north',
            highlight: aligned,
          ),
        ],
      );
    },
  );
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.title,
    required this.detail,
    this.highlight = false,
  });
  final String title;
  final String detail;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 22,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: highlight ? theme.colorScheme.primary : null,
          ),
        ),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _StaticQibla extends StatelessWidget {
  const _StaticQibla({required this.qibla, required this.message});
  final double qibla;
  final String message;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Dial(heading: 0, qibla: qibla, aligned: false),
      const SizedBox(height: Gap.md),
      _Readout(
        title: 'Qibla is ${qibla.round()}° clockwise from North',
        detail: message,
      ),
    ],
  );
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

  static const double maxSize = 320;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    final accent = aligned ? cs.primary : colors.gold;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxSize),
      child: AspectRatio(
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
                  ring: colors.controlBorder,
                  text: cs.onSurface,
                  accent: accent,
                  north: cs.primary,
                  band: colors.goldOnBrandCard,
                  fill: cs.surface,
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
    required this.north,
    required this.band,
  });
  final double qibla;
  final Color ring, text, accent, fill, north, band;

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
            fontFamily: AppTheme.uiFont,
            color: col,
            fontSize: 16,
            fontWeight: FontWeight.w600,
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

    label('N', 0, north);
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
    // Keeps the black Kaaba visible on the dark theme.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: kaaba, width: 30, height: 30),
        const Radius.circular(6),
      ),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRect(
      Rect.fromCenter(center: kaaba.translate(0, -6), width: 30, height: 4),
      Paint()..color = band,
    );
  }

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.qibla != qibla || o.accent != accent || o.text != text;
}
