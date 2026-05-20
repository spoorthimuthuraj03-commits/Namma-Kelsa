import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated background with tiny drifting dust particles.
/// Particles are 1.5–3.5 px radius — subtle, not distracting.
class FloatingOrbsBackground extends StatefulWidget {
  const FloatingOrbsBackground({super.key});

  @override
  State<FloatingOrbsBackground> createState() => _FloatingOrbsBackgroundState();
}

class _FloatingOrbsBackgroundState extends State<FloatingOrbsBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    // Generate 40 tiny particles with random properties
    final rng = math.Random(42);
    _particles = List.generate(40, (i) {
      return _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.0 + rng.nextDouble() * 2.5,   // 1.0 – 3.5 px
        speed: 0.008 + rng.nextDouble() * 0.012, // slow drift
        angle: rng.nextDouble() * 2 * math.pi,
        opacity: 0.08 + rng.nextDouble() * 0.18, // very subtle
        phase: rng.nextDouble(),
      );
    });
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
          painter: _DustPainter(
            progress: _ctrl.value,
            particles: _particles,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _DustPainter extends CustomPainter {
  const _DustPainter({required this.progress, required this.particles});

  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    // Deep charcoal base
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF080A0F),
    );

    for (final p in particles) {
      // Each particle drifts in a slow sine wave path
      final t = (progress + p.phase) % 1.0;
      final angle = p.angle + t * 2 * math.pi * p.speed * 10;
      final dx = math.sin(angle) * 0.04 * size.width;
      final dy = math.cos(angle * 0.7) * 0.04 * size.height;

      // Slow upward drift — wraps around
      final yOffset = (p.y - t * p.speed * 8) % 1.0;

      final cx = p.x * size.width + dx;
      final cy = (yOffset < 0 ? yOffset + 1.0 : yOffset) * size.height + dy;

      final paint = Paint()
        ..color = const Color(0xFFFFCC00).withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(cx, cy), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_DustPainter old) => old.progress != progress;
}

class _Particle {
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.angle,
    required this.opacity,
    required this.phase,
  });

  final double x, y, radius, speed, angle, opacity, phase;
}
