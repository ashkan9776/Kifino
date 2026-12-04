import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion_prefs.dart';

/// One glowing light source in an [AuroraBackground].
class AuroraBlob {
  final Color color;

  /// Resting centre, in −1…1 of the box.
  final Alignment center;

  /// Radius as a fraction of the box's longest side.
  final double radius;

  /// How far (in −1…1 units) the blob wanders, and its phase.
  final double drift;
  final double phase;

  const AuroraBlob({
    required this.color,
    required this.center,
    this.radius = 0.6,
    this.drift = 0.25,
    this.phase = 0,
  });
}

/// Slow-moving coloured light over a deep base: the backdrop of Kifino's
/// hero surfaces. Painted on its own layer ([RepaintBoundary]); freezes on
/// reduced motion.
class AuroraBackground extends StatefulWidget {
  final Gradient base;
  final List<AuroraBlob> blobs;
  final Duration period;
  final Widget? child;

  const AuroraBackground({
    super.key,
    required this.base,
    required this.blobs,
    this.period = const Duration(seconds: 18),
    this.child,
  });

  /// Brand aurora: Firoozeh, indigo and a whisper of gold over Ink.
  factory AuroraBackground.brand({Key? key, Widget? child, bool dark = false}) {
    return AuroraBackground(
      key: key,
      base: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xFF0B1A26), Color(0xFF0A0F1A), Color(0xFF070B14)]
            : const [Color(0xFF0F2A36), Color(0xFF0F1B2E), Color(0xFF0B1220)],
      ),
      blobs: const [
        AuroraBlob(
          color: Color(0xFF14A39B),
          center: Alignment(0.9, -0.9),
          radius: 0.75,
          drift: 0.3,
        ),
        AuroraBlob(
          color: Color(0xFF4F5BD5),
          center: Alignment(-0.9, 0.6),
          radius: 0.7,
          drift: 0.35,
          phase: 2.1,
        ),
        AuroraBlob(
          color: Color(0xFFE2B84A),
          center: Alignment(-0.3, -1.1),
          radius: 0.42,
          drift: 0.25,
          phase: 4.2,
        ),
      ],
      child: child,
    );
  }

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _c
        ..stop()
        ..value = 0.15;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _AuroraPainter(widget.base, widget.blobs, _c),
        child: widget.child,
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final Gradient base;
  final List<AuroraBlob> blobs;
  final Animation<double> t;

  _AuroraPainter(this.base, this.blobs, this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = base.createShader(rect));
    final a = t.value * 2 * math.pi;
    final longest = size.longestSide;
    for (final b in blobs) {
      final cx = b.center.x + math.sin(a + b.phase) * b.drift;
      final cy = b.center.y + math.cos(a * 0.8 + b.phase) * b.drift * 0.7;
      final center = Offset(
        (cx + 1) / 2 * size.width,
        (cy + 1) / 2 * size.height,
      );
      final r = longest * b.radius;
      final paint = Paint()
        ..blendMode = BlendMode.screen
        ..shader = RadialGradient(
          colors: [
            b.color.withValues(alpha: 0.55),
            b.color.withValues(alpha: 0.18),
            b.color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.base != base || old.blobs != blobs;
}
