import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The fine engraved rosette found on banknotes and cheques (guilloché),
/// drawn in hairlines. Kifino's signature texture for money surfaces: it
/// says "this is money" without a single dollar sign.
class GuillochePainter extends CustomPainter {
  final Color color;

  /// Centre of the rosette, in −1…1 of the box.
  final Alignment center;

  /// Outer radius as a fraction of the box's shortest side.
  final double scale;

  /// Rotation (radians) — animate for a slow, living engraving.
  final double rotation;

  const GuillochePainter({
    required this.color,
    this.center = const Alignment(0.85, 0.9),
    this.scale = 0.95,
    this.rotation = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(
      (center.x + 1) / 2 * size.width,
      (center.y + 1) / 2 * size.height,
    );
    final outer = size.shortestSide * scale;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..isAntiAlias = true;

    // Nested hypotrochoid rings: R − r = n·r closes after one turn, and
    // d < r keeps smooth petals (no loops) — the classic banknote rosette.
    const rings = 6;
    for (var ring = 0; ring < rings; ring++) {
      final big = outer * (1 - ring * 0.11);
      final lobes = 14 + ring * 2;
      final small = big / (lobes + 1);
      final d = small * (0.55 + ring * 0.07);
      paint.color = color.withValues(alpha: color.a * (1 - ring * 0.1));
      final path = Path();
      const steps = 900;
      final k = (big - small) / small;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps * 2 * math.pi;
        final x = (big - small) * math.cos(t) + d * math.cos(k * t);
        final y = (big - small) * math.sin(t) - d * math.sin(k * t);
        final rx = x * math.cos(rotation) - y * math.sin(rotation);
        final ry = x * math.sin(rotation) + y * math.cos(rotation);
        final p = c + Offset(rx, ry) * 0.5;
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(GuillochePainter old) =>
      old.color != color ||
      old.rotation != rotation ||
      old.center != center ||
      old.scale != scale;
}
