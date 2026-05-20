import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// A widget that wraps its [child] with a real-time gyroscope/accelerometer-
/// driven 3-D tilt effect.
///
/// It listens to the device accelerometer, maps the gravity vector into
/// pitch/roll angles and applies a perspective Matrix4 transform to create
/// an immersive parallax-style card tilt.  A subtle gold shimmer highlight
/// shifts across the surface matching the tilt direction.
class GyroTiltCard extends StatefulWidget {
  const GyroTiltCard({
    required this.child,
    super.key,
    this.maxTiltDeg = 10.0,
    this.perspective = 0.0012,
    this.borderRadius = 20.0,
    this.glowColor = const Color(0xFFFFD000),
    this.showShimmer = true,
  });

  final Widget child;

  /// Maximum tilt angle in degrees (default 10°).
  final double maxTiltDeg;

  /// Perspective depth factor — larger = stronger 3-D look (default 0.0012).
  final double perspective;

  /// Corner radius used for the shimmer clip.
  final double borderRadius;

  /// Gold shimmer highlight color.
  final Color glowColor;

  /// Whether to draw the moving light-reflection shimmer on top.
  final bool showShimmer;

  @override
  State<GyroTiltCard> createState() => _GyroTiltCardState();
}

class _GyroTiltCardState extends State<GyroTiltCard>
    with SingleTickerProviderStateMixin {
  StreamSubscription<AccelerometerEvent>? _sub;

  // Current smoothed tilt in radians
  double _tiltX = 0.0; // pitch  (up/down)
  double _tiltY = 0.0; // roll   (left/right)

  // Low-pass filter factor — lower = smoother / more sluggish
  static const double _alpha = 0.12;

  @override
  void initState() {
    super.initState();
    _sub = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 16), // ~60 fps
    ).listen(_onAccel);
  }

  void _onAccel(AccelerometerEvent e) {
    // Gravity-normalised range: ±9.8 m/s²
    // Map to ±1 then clamp so we get a nice bounded tilt.
    final rawX = (e.y / 9.8).clamp(-1.0, 1.0);   // phone tilt left/right
    final rawY = (e.x / 9.8).clamp(-1.0, 1.0);   // phone tilt up/down

    setState(() {
      _tiltX += (_alpha * (rawX - _tiltX));
      _tiltY += (_alpha * (rawY - _tiltY));
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxRad = widget.maxTiltDeg * math.pi / 180;

    // Clamp tilt to max angle
    final tx = _tiltX.clamp(-1.0, 1.0) * maxRad;
    final ty = _tiltY.clamp(-1.0, 1.0) * maxRad;

    // Build the perspective matrix
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, widget.perspective)   // perspective
      ..rotateX(tx)
      ..rotateY(-ty);

    // Shimmer position — normalised 0..1
    final shimX = (_tiltY.clamp(-1.0, 1.0) + 1) / 2;
    final shimY = (_tiltX.clamp(-1.0, 1.0) + 1) / 2;

    return Transform(
      transform: matrix,
      alignment: Alignment.center,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,

          // ── Moving shimmer highlight overlay ────────────────────────────
          if (widget.showShimmer)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(
                          shimX * 2 - 1,          // -1..+1
                          shimY * 2 - 1,
                        ),
                        radius: 1.2,
                        colors: [
                          widget.glowColor.withValues(alpha: 0.18),
                          widget.glowColor.withValues(alpha: 0.04),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.35, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
