import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion_prefs.dart';

/// Makes a "money object" (net-worth card, a wallet card) feel physical:
/// it leans toward the finger in real perspective, a soft specular sheen
/// slides across it, and its shadow shifts the other way. When idle it
/// drifts very slightly, like something held in the hand.
///
/// Uses a [Listener], so taps, InkWells and scrolling underneath keep
/// working. Holds still when the OS asks for reduced motion.
class Tilt3D extends StatefulWidget {
  final Widget child;

  /// Corner radius of [child], for the sheen and shadow.
  final BorderRadius borderRadius;

  /// Maximum lean, in radians, at the card's edge.
  final double maxAngle;

  /// Slow ambient drift while untouched.
  final bool idleFloat;

  /// Shadow colour under the card (the shadow follows the tilt).
  final Color? shadowColor;

  /// Draw the moving shadow / specular sheen. Turn both off when the child
  /// isn't one card-shaped surface (e.g. a fanned group of cards that
  /// carry their own shadows).
  final bool castShadow;
  final bool sheen;

  const Tilt3D({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.maxAngle = 0.13,
    this.idleFloat = true,
    this.shadowColor,
    this.castShadow = true,
    this.sheen = true,
  });

  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> with TickerProviderStateMixin {
  /// Finger position mapped to −1…1 on both axes; zero = flat.
  Offset _target = Offset.zero;
  Offset _current = Offset.zero;
  bool _touching = false;

  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..addListener(_onSettleTick);
  Offset _settleFrom = Offset.zero;

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = reduceMotionOf(context);
    if (widget.idleFloat && !_reduce) {
      if (!_float.isAnimating) _float.repeat();
    } else {
      _float.stop();
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    _float.dispose();
    super.dispose();
  }

  void _onSettleTick() {
    final t = Curves.elasticOut.transform(_settle.value);
    setState(() => _current = Offset.lerp(_settleFrom, Offset.zero, t)!);
  }

  void _track(PointerEvent e, Size size) {
    if (_reduce || size.isEmpty) return;
    final dx = (e.localPosition.dx / size.width) * 2 - 1;
    final dy = (e.localPosition.dy / size.height) * 2 - 1;
    _target = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
    _settle.stop();
    setState(() {
      _touching = true;
      // A little easing so the card follows rather than snaps.
      _current = Offset.lerp(_current, _target, 0.55)!;
    });
  }

  void _release() {
    if (!_touching) return;
    _touching = false;
    _settleFrom = _current;
    _settle.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 0,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
        );
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) => _track(e, context.size ?? size),
          onPointerMove: (e) => _track(e, context.size ?? size),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: AnimatedBuilder(
            animation: _float,
            child: widget.child,
            builder: (context, child) {
              var tilt = _current;
              if (!_touching && widget.idleFloat && !_reduce) {
                final a = _float.value * 2 * math.pi;
                tilt += Offset(math.sin(a) * 0.22, math.cos(a * 2) * 0.12);
              }
              return _paint(context, tilt, child!);
            },
          ),
        );
      },
    );
  }

  Widget _paint(BuildContext context, Offset tilt, Widget child) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rx = -tilt.dy * widget.maxAngle;
    final ry = tilt.dx * widget.maxAngle;
    final lift = tilt.distance.clamp(0.0, 1.4);
    final shadow =
        widget.shadowColor ?? (isDark ? Colors.black : const Color(0xFF0F1B2E));

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0011)
      ..rotateX(rx)
      ..rotateY(ry);

    return Transform(
      transform: transform,
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: [
            if (widget.castShadow)
              BoxShadow(
                color: shadow.withValues(alpha: isDark ? 0.55 : 0.28),
                blurRadius: 28 + lift * 10,
                spreadRadius: -6,
                offset: Offset(-tilt.dx * 10, 16 - tilt.dy * 8),
              ),
          ],
        ),
        child: Stack(
          // Keep the parent's width: a loose Stack would shrink-wrap the
          // card to its text.
          fit: StackFit.passthrough,
          children: [
            child,
            // Specular sheen: a soft diagonal band of light that slides
            // across the surface opposite to the lean.
            if (widget.sheen)
              Positioned.fill(
                child: IgnorePointer(
                  child: ClipRRect(
                    borderRadius: widget.borderRadius,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-1.2 - tilt.dx, -1.0 - tilt.dy),
                          end: Alignment(1.2 - tilt.dx, 1.0 - tilt.dy),
                          colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: 0.05 + lift * 0.07),
                            Colors.white.withValues(alpha: 0),
                          ],
                          stops: const [0.3, 0.5, 0.7],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
