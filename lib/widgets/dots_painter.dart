import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T17: three dots that grow and shrink one after another, all from ONE
/// repeating controller. Dot i is shifted by a third of a cycle.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const count = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final maxRadius = size.height / 2;
    final gap = size.width / count;
    for (var i = 0; i < count; i++) {
      // sin((progress + i / 3) * 2π) is in -1..1; map it to 0.3..1 of max.
      final wave = math.sin((progress.value + i / count) * 2 * math.pi);
      final radius = maxRadius * (0.65 + 0.35 * wave);
      canvas.drawCircle(
        Offset(gap * i + gap / 2, size.height / 2),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
