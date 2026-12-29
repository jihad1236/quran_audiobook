import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../domain/entities/prayer_dashboard.dart';
import '../pages/explore_common.dart';

/// How close (degrees) the phone must point to count as facing the Qibla.
const double _tolerance = 5;

/// Signed turn from [heading] to [target] in -180..180; positive is clockwise.
double turnTo(double target, double heading) =>
    (target - heading + 540) % 360 - 180;

/// Dial that follows the device compass. Without a sensor (web, desktop, some
/// phones) it stays north-up.
class QiblaCompass extends StatefulWidget {
  const QiblaCompass({
    super.key,
    required this.qibla,
    required this.lat,
    required this.lng,
    this.events,
  });

  final QiblaInfo qibla;
  final double lat;
  final double lng;

  /// Overrides the device sensor in tests.
  final Stream<CompassEvent>? events;

  @override
  State<QiblaCompass> createState() => _QiblaCompassState();
}

class _QiblaCompassState extends State<QiblaCompass> {
  static const _channel = MethodChannel('quran_audiobook/compass');

  Stream<CompassEvent>? _events;

  /// Magnetic-to-true-north correction. iOS already reports true north.
  double _declination = 0;
  bool _aligned = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    _events =
        widget.events ?? (_isAndroid || isIos ? FlutterCompass.events : null);
    _loadDeclination();
  }

  @override
  void didUpdateWidget(QiblaCompass old) {
    super.didUpdateWidget(old);
    if (old.lat != widget.lat || old.lng != widget.lng) _loadDeclination();
  }

  Future<void> _loadDeclination() async {
    if (!_isAndroid) return;
    try {
      final value = await _channel.invokeMethod<double>('declination', {
        'lat': widget.lat,
        'lng': widget.lng,
      });
      if (mounted && value != null) setState(() => _declination = value);
    } on PlatformException catch (e) {
      debugPrint('No magnetic declination: $e');
    } on MissingPluginException catch (e) {
      debugPrint('No magnetic declination: $e');
    }
  }

  void _setAligned(bool value) {
    if (value == _aligned) return;
    _aligned = value;
    if (value) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<CompassEvent>(
    stream: _events,
    builder: (context, snapshot) {
      final raw = snapshot.data?.heading;
      // iOS sends -1 while true north is still unknown.
      final heading = raw == null || raw == -1
          ? null
          : (raw + _declination) % 360;
      final turn = heading == null
          ? null
          : turnTo(widget.qibla.direction.toDouble(), heading);
      _setAligned(turn != null && turn.abs() <= _tolerance);

      final accuracy = snapshot.data?.accuracy;
      // Android reports 45 for low and nothing for unreliable.
      final calibrate =
          heading != null &&
          (accuracy == null || accuracy > (_isAndroid ? 30 : 25));

      return Column(
        children: [
          HeroCard(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  RepaintBoundary(
                    child: _Dial(
                      heading: heading ?? 0,
                      qibla: widget.qibla.direction.toDouble(),
                      aligned: _aligned,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${widget.qibla.direction}° ${widget.qibla.compassBearing}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${widget.qibla.distanceKm} km to the Kaaba',
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (turn != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _aligned
                          ? 'You are facing the Qibla'
                          : 'Turn ${turn > 0 ? 'right' : 'left'} '
                                '${turn.abs().round()}°',
                      style: const TextStyle(
                        color: AppColors.softGold,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Your heading: ${heading!.round() % 360}°',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            heading == null
                ? 'No compass reading. Find north with a compass, point the '
                      'top of your phone there, then face along the arrow.'
                : calibrate
                ? 'Compass accuracy is low. Move your phone in a figure 8, '
                      'away from metal and magnets.'
                : 'Hold your phone flat and turn until the 🕋 is at the top.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(context),
          ),
        ],
      );
    },
  );
}

/// The top of the dial is where the phone points; the N/E/S/W ring and the
/// Qibla arrow turn against the heading.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.heading,
    required this.qibla,
    required this.aligned,
  });

  final double heading;
  final double qibla;
  final bool aligned;

  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final accent = aligned ? AppColors.green : AppColors.softGold;
    return Column(
      children: [
        Icon(Icons.arrow_drop_down_rounded, size: 32, color: accent),
        Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.3),
            border: Border.all(color: accent, width: aligned ? 6 : 3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: -_radians(heading),
                child: Stack(
                  children: [
                    for (final (label, alignment) in const [
                      ('N', Alignment.topCenter),
                      ('E', Alignment.centerRight),
                      ('S', Alignment.bottomCenter),
                      ('W', Alignment.centerLeft),
                    ])
                      Align(
                        alignment: alignment,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: label == 'N'
                                  ? AppColors.softGold
                                  : Colors.white70,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Transform.rotate(
                angle: _radians(qibla - heading),
                child: Icon(Icons.navigation_rounded, size: 100, color: accent),
              ),
              // The Kaaba sits at its real bearing; the emoji stays upright.
              Transform.rotate(
                angle: _radians(qibla - heading),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Transform.rotate(
                      angle: -_radians(qibla - heading),
                      child: const Text('🕋', style: TextStyle(fontSize: 28)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
