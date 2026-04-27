// ═══════════════════════════════════════════════════════
//  StarFieldBg — Animated Star Background
//  Matches the website's space/sci-fi aesthetic
// ═══════════════════════════════════════════════════════

import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class StarFieldBg extends StatefulWidget {
  final int starCount;
  const StarFieldBg({super.key, this.starCount = 80});

  @override
  State<StarFieldBg> createState() => _StarFieldBgState();
}

class _StarFieldBgState extends State<StarFieldBg>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_Star> _stars;
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _stars = List.generate(
      widget.starCount,
      (_) => _Star.random(_rng),
    );
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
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
      builder: (_, __) => CustomPaint(
        painter: _StarPainter(_stars, _ctrl.value),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _Star {
  final double x;
  final double y;
  final double size;
  final double twinkleOffset;
  final double opacity;

  _Star({
    required this.x,
    required this.y,
    required this.size,
    required this.twinkleOffset,
    required this.opacity,
  });

  factory _Star.random(Random rng) => _Star(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: rng.nextDouble() * 1.8 + 0.4,
        twinkleOffset: rng.nextDouble(),
        opacity: rng.nextDouble() * 0.5 + 0.2,
      );
}

class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final double animValue;

  _StarPainter(this.stars, this.animValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final twinkle = sin((animValue + star.twinkleOffset) * pi);
      final opacity = (star.opacity + twinkle * 0.3).clamp(0.05, 0.9);

      final paint = Paint()
        ..color = AppColors.terminalWhite.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      // Occasional blue-tinted stars
      if (star.twinkleOffset > 0.8) {
        paint.color = AppColors.terminalCyan.withOpacity(opacity * 0.7);
      }

      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.animValue != animValue;
}
