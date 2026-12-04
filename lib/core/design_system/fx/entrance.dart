import 'package:flutter/material.dart';

import 'motion_prefs.dart';

/// Staggered arrival for a screen's sections: each rises a few pixels and
/// fades in, [index] × 55 ms after the first. Plays once per mount; no
/// timers (safe in widget tests); instant on reduced motion.
class Entrance extends StatefulWidget {
  final int index;
  final Widget child;
  final double offsetY;

  const Entrance({
    super.key,
    required this.index,
    required this.child,
    this.offsetY = 18,
  });

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  static const _step = 55;
  static const _own = 520;
  static const _maxIndex = 8;

  late final int _delay = widget.index.clamp(0, _maxIndex) * _step;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delay + _own),
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(_delay / (_delay + _own), 1, curve: Curves.easeOutCubic),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotionOf(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final v = _t.value;
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, (1 - v) * widget.offsetY),
            child: child,
          ),
        );
      },
    );
  }
}
