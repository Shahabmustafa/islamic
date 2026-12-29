import 'dart:async';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/magnetic_north.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../prayer/location_sheet.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  /// Phones without the sensor send no event at all, so waiting must end.
  static const _sensorTimeout = Duration(seconds: 4);

  bool get _hasCompass =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  bool _wasAligned = false;
  bool _timedOut = false;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    if (_hasCompass) {
      _timeout = Timer(_sensorTimeout, () => setState(() => _timedOut = true));
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final qibla = Qibla(Coordinates(s.location.lat, s.location.lon)).direction;
    final correction = _hasCompass
        ? compassCorrection(s.location.lat, s.location.lon)
        : 0.0;
    final km =
        Geolocator.distanceBetween(
          s.location.lat,
          s.location.lon,
          Qibla.MAKKAH.latitude,
          Qibla.MAKKAH.longitude,
        ) /
        1000;

    return ListView(
      padding: EdgeInsets.only(bottom: Gap.xl + bottomInset(context)),
      children: [
        TabHeader(
          title: 'Qibla',
          locationName: s.location.name.split(',').first,
          onLocationTap: () => showLocationSheet(context),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.page),
          child: _hasCompass
              ? _liveCompass(qibla, km, correction)
              : _staticCompass(
                  qibla,
                  km,
                  'A live compass needs a phone with a magnetic sensor.',
                ),
        ),
      ],
    );
  }

  Widget _liveCompass(double qibla, double km, double correction) =>
      StreamBuilder<CompassEvent>(
        stream: FlutterCompass.events,
        builder: (context, snap) {
          final sensor = snap.data?.heading;
          if (sensor == null) {
            final failed =
                snap.hasError ||
                snap.connectionState == ConnectionState.active ||
                _timedOut;
            if (failed) {
              return _staticCompass(
                qibla,
                km,
                'Compass sensor not available on this device.',
              );
            }
            return _QiblaBody(
              dial: const _Dial(center: CircularProgressIndicator()),
              qibla: qibla,
              km: km,
              note: const _CompassNote(),
            );
          }
          final heading = sensor + correction;
          final diff = ((qibla - heading + 540) % 360) - 180; // -180..180
          final aligned = diff.abs() < 3;
          if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
          _wasAligned = aligned;
          return _QiblaBody(
            dial: _Dial(
              heading: heading,
              qibla: qibla,
              sweep: diff,
              aligned: aligned,
              showPointer: true,
              center: aligned
                  ? const _AlignedLabel()
                  : _AngleLabel(
                      degrees: diff.abs().round(),
                      caption: diff > 0 ? 'Turn right' : 'Turn left',
                    ),
            ),
            qibla: qibla,
            km: km,
            note: _CompassNote(lowAccuracy: (snap.data?.accuracy ?? 0) >= 45),
          );
        },
      );

  /// North stays at the top; the arc shows the bearing clockwise from it.
  Widget _staticCompass(double qibla, double km, String message) => _QiblaBody(
    dial: _Dial(
      qibla: qibla,
      sweep: qibla,
      center: _AngleLabel(degrees: qibla.round(), caption: 'from true north'),
    ),
    qibla: qibla,
    km: km,
    note: Text(message, style: Theme.of(context).textTheme.bodyMedium),
  );
}

class _QiblaBody extends StatelessWidget {
  const _QiblaBody({
    required this.dial,
    required this.qibla,
    required this.km,
    required this.note,
  });
  final Widget dial;
  final double qibla;
  final double km;
  final Widget note;

  static String _grouped(int n) => n.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: Gap.sm),
      Center(child: dial),
      const SizedBox(height: Gap.xl),
      RowGroup(
        children: [
          _Fact(label: 'Qibla bearing', value: '${qibla.round()}°'),
          _Fact(
            label: 'Distance to Makkah',
            value: '${_grouped(km.round())} km',
          ),
        ],
      ),
      const SizedBox(height: Gap.lg),
      note,
    ],
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        // With large fonts the value moves below the label.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: Gap.md,
          children: [
            Text(
              label,
              style: text.bodyLarge?.copyWith(
                color: AppColors.of(context).muted,
              ),
            ),
            Text(
              value,
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Calibration help. Gets a heading when the sensor reports low accuracy.
class _CompassNote extends StatelessWidget {
  const _CompassNote({this.lowAccuracy = false});
  final bool lowAccuracy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lowAccuracy)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.xs),
            child: Text(
              'Compass accuracy is low',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        Text(
          'Keep the phone flat and away from metal or magnets. If the direction drifts, move the phone in a figure-8 to calibrate the compass.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _AngleLabel extends StatelessWidget {
  const _AngleLabel({required this.degrees, required this.caption});
  final int degrees;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$degrees°',
          textDirection: TextDirection.ltr,
          style: text.displayMedium?.copyWith(
            // Keeps the number still while the digits change.
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          caption,
          textAlign: TextAlign.center,
          style: text.bodyLarge?.copyWith(color: AppColors.of(context).muted),
        ),
      ],
    );
  }
}

class _AlignedLabel extends StatelessWidget {
  const _AlignedLabel();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 160, // breaks the sentence into two lines
    child: Text(
      'You are facing the Qibla',
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(color: Colors.white),
    ),
  );
}

/// Compass dial. The marks turn with the phone, the letters stay upright, and
/// an arc on the rim runs from the phone's direction to the Kaaba.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.center,
    this.heading = 0,
    this.qibla,
    this.sweep = 0,
    this.aligned = false,
    this.showPointer = false,
  });

  final Widget center;
  final double heading;

  /// Null while the sensor is starting: the dial shows without the Kaaba.
  final double? qibla;

  /// Signed degrees from the top of the dial to the Kaaba.
  final double sweep;
  final bool aligned;
  final bool showPointer;

  static const double maxSize = 340;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = AppColors.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxSize),
      child: AspectRatio(
        aspectRatio: 1,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: aligned ? 1 : 0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          builder: (context, t, child) => CustomPaint(
            painter: _DialPainter(
              heading: heading,
              qibla: qibla,
              sweep: sweep,
              showPointer: showPointer,
              page: Theme.of(context).scaffoldBackgroundColor,
              fill: Color.lerp(cs.surface, colors.brandCard, t)!,
              rim: Color.lerp(colors.controlBorder, colors.brandCard, t)!,
              tick: Color.lerp(
                colors.controlBorder,
                colors.onBrandCardMuted,
                t,
              )!,
              ink: Color.lerp(cs.onSurface, Colors.white, t)!,
              north: Color.lerp(cs.primary, Colors.white, t)!,
              arc: colors.gold,
              band: colors.goldOnBrandCard,
            ),
            child: child,
          ),
          child: Center(
            // The text must stay between the letters at every font size.
            child: FractionallySizedBox(
              widthFactor: 0.46,
              heightFactor: 0.36,
              child: FittedBox(fit: BoxFit.scaleDown, child: center),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.heading,
    required this.qibla,
    required this.sweep,
    required this.showPointer,
    required this.page,
    required this.fill,
    required this.rim,
    required this.tick,
    required this.ink,
    required this.north,
    required this.arc,
    required this.band,
  });

  final double heading, sweep;
  final double? qibla;
  final bool showPointer;
  final Color page, fill, rim, tick, ink, north, arc, band;

  static const double _kaabaSize = 34;
  static const double _kaabaGap = 5; // page-colored gap around the Kaaba

  /// Unit vector for [deg] clockwise from the top of the dial.
  static Offset _dir(double deg) {
    final a = (deg - 90) * math.pi / 180;
    return Offset(math.cos(a), math.sin(a));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - _kaabaSize / 2 - _kaabaGap;

    canvas.drawCircle(c, r, Paint()..color = fill);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = rim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    for (var d = 0; d < 360; d += 5) {
      final major = d % 30 == 0;
      final dir = _dir(d - heading);
      canvas.drawLine(
        c + dir * (r - 5),
        c + dir * (r - (major ? 16 : 10)),
        Paint()
          ..color = major ? ink : tick
          ..strokeWidth = major ? 2 : 1
          ..strokeCap = StrokeCap.round,
      );
    }

    _letter(canvas, 'N', c + _dir(-heading) * (r - 32), north);
    _letter(canvas, 'E', c + _dir(90 - heading) * (r - 32), ink);
    _letter(canvas, 'S', c + _dir(180 - heading) * (r - 32), ink);
    _letter(canvas, 'W', c + _dir(270 - heading) * (r - 32), ink);

    if (qibla == null) return;

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      sweep * math.pi / 180,
      false,
      Paint()
        ..color = arc
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    if (showPointer) _pointer(canvas, c.translate(0, -r));
    _kaaba(canvas, c + _dir(qibla! - heading) * r);
  }

  /// Marks the direction the top of the phone points to.
  void _pointer(Canvas canvas, Offset top) {
    final path = Path()
      ..moveTo(top.dx, top.dy + 2)
      ..lineTo(top.dx + 10, top.dy + 19)
      ..lineTo(top.dx - 10, top.dy + 19)
      ..close();
    // The outline in the dial color hides the marks passing behind it.
    canvas.drawPath(
      path,
      Paint()
        ..color = fill
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(path, Paint()..color = ink);
  }

  void _letter(Canvas canvas, String t, Offset at, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  void _kaaba(Canvas canvas, Offset at) {
    final box = Rect.fromCenter(
      center: at,
      width: _kaabaSize,
      height: _kaabaSize,
    );
    final shape = RRect.fromRectAndRadius(box, const Radius.circular(4));
    canvas.drawRRect(shape.inflate(_kaabaGap), Paint()..color = page);
    canvas.drawRRect(shape, Paint()..color = AppColors.kaaba);
    final gold = Paint()..color = band;
    canvas.drawRect(Rect.fromLTWH(box.left, box.top + 8, _kaabaSize, 4), gold);
    canvas.drawRect(
      Rect.fromLTWH(box.right - 13, box.bottom - 14, 7, 14),
      gold,
    );
    // Keeps the black Kaaba visible on the dark theme.
    canvas.drawRRect(
      shape,
      Paint()
        ..color = arc
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.heading != heading ||
      o.qibla != qibla ||
      o.sweep != sweep ||
      o.showPointer != showPointer ||
      o.fill != fill ||
      o.ink != ink ||
      o.page != page;
}
