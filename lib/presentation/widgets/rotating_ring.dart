import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class RotatingRings extends StatefulWidget {
  final double size;

  const RotatingRings({super.key, required this.size});

  @override
  State<RotatingRings> createState() => _RotatingRingsState();
}

class _RotatingRingsState extends State<RotatingRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final _MultiRingPainter _painter;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
    _painter = _MultiRingPainter(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.size, widget.size),
        isComplex: true,
        painter: _painter,
      ),
    );
  }
}

class _MultiRingPainter extends CustomPainter {
  _MultiRingPainter(this.animation) : super(repaint: animation);
  final Animation<double> animation;

  static const List<_RingConfig> rings = [
    _RingConfig(
      colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)], // Ungu
      sweepAngle: 1.55,
      rotationSpeed: 1.0,
    ),
    _RingConfig(
      colors: [Color(0xFF00D2FF), Color(0xFF3A7BD5)], // Biru
      sweepAngle: 1.28,
      rotationSpeed: -2.0, // Arah berlawanan
    ),
    _RingConfig(
      colors: [Color(0xFF1D976C), Color(0xFF93F9B9)], // Hijau
      sweepAngle: 1.68,
      rotationSpeed: 3.0,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 - 20;
    const strokeWidth = 25.0;

    // 1. GAMBAR BACKGROUND RING (Lingkaran gelap di belakang)
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = const Color(0xFF1A1A2E); 
    canvas.drawCircle(center, baseRadius, bgPaint);

    for (int i = 0; i < rings.length; i++) {
      final ring = rings[i];
      final radius = baseRadius;
      final rect = Rect.fromCircle(center: center, radius: radius);
      final startAngle =
          (-pi / 2) + (2 * pi * progress * ring.rotationSpeed) + (i * pi / 2);
      final endAngle = startAngle + ring.sweepAngle;

      // EFEK GLOW 
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = ring.colors.last.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawArc(rect, startAngle, ring.sweepAngle, false, glowPaint);

      // 3. MAIN RING DENGAN GRADASI
      final startPoint = _pointOnCircle(center, radius, startAngle);
      final endPoint = _pointOnCircle(center, radius, endAngle);
      final mainPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          startPoint,
          endPoint,
          ring.colors,
          const [0.0, 1.0],
          TileMode.clamp,
        );

      canvas.drawArc(rect, startAngle, ring.sweepAngle, false, mainPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MultiRingPainter oldDelegate) =>
      oldDelegate.animation != animation;
}

class _RingConfig {
  final List<Color> colors;
  final double sweepAngle;
  final double rotationSpeed;

  const _RingConfig({
    required this.colors,
    required this.sweepAngle,
    required this.rotationSpeed,
  });
}

Offset _pointOnCircle(Offset center, double radius, double angle) {
  return Offset(
    center.dx + radius * cos(angle),
    center.dy + radius * sin(angle),
  );
}
