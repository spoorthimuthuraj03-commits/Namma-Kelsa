import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A high-performance animated background that renders drifting
/// gradient orbs in amber-gold and deep carbon tones.
class FloatingOrbsBackground extends StatefulWidget {
  const FloatingOrbsBackground({super.key});

  @override
  State<FloatingOrbsBackground> createState() => _FloatingOrbsBackgroundState();
}

class _FloatingOrbsBackgroundState extends State<FloatingOrbsBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return CustomPaint(
          painter: _OrbsPainter(progress: _ctrl.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _OrbsPainter extends CustomPainter {
  const _OrbsPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Deep charcoal base
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF080A0F),
    );

    final orbs = [
      _OrbConfig(
        baseX: 0.15,
        baseY: 0.2,
        radius: 0.38,
        driftX: 0.12,
        driftY: 0.08,
        phase: 0.0,
        colors: [const Color(0xFFFFD000).withValues(alpha: 0.22), Colors.transparent],
      ),
      _OrbConfig(
        baseX: 0.85,
        baseY: 0.15,
        radius: 0.30,
        driftX: -0.10,
        driftY: 0.14,
        phase: 0.33,
        colors: [const Color(0xFFFF8F00).withValues(alpha: 0.18), Colors.transparent],
      ),
      _OrbConfig(
        baseX: 0.55,
        baseY: 0.7,
        radius: 0.35,
        driftX: 0.08,
        driftY: -0.12,
        phase: 0.66,
        colors: [const Color(0xFFFFAB00).withValues(alpha: 0.15), Colors.transparent],
      ),
      _OrbConfig(
        baseX: 0.1,
        baseY: 0.75,
        radius: 0.22,
        driftX: 0.06,
        driftY: -0.06,
        phase: 0.18,
        colors: [const Color(0xFF4A3800).withValues(alpha: 0.45), Colors.transparent],
      ),
      _OrbConfig(
        baseX: 0.9,
        baseY: 0.8,
        radius: 0.28,
        driftX: -0.07,
        driftY: -0.08,
        phase: 0.5,
        colors: [const Color(0xFF1E1A00).withValues(alpha: 0.7), Colors.transparent],
      ),
    ];

    for (final orb in orbs) {
      final angle = 2 * math.pi * ((progress + orb.phase) % 1.0);
      final cx = (orb.baseX + math.sin(angle) * orb.driftX) * size.width;
      final cy = (orb.baseY + math.cos(angle) * orb.driftY) * size.height;
      final r = orb.radius * size.shortestSide;

      final paint = Paint()
        ..shader = RadialGradient(colors: orb.colors).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
        );
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
  }

  @override
  bool shouldRepaint(_OrbsPainter old) => old.progress != progress;
}

class _OrbConfig {
  const _OrbConfig({
    required this.baseX,
    required this.baseY,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.colors,
  });

  final double baseX, baseY, radius, driftX, driftY, phase;
  final List<Color> colors;
}
