import 'package:flutter/material.dart';

/// A dimensional icon tile: a lit gradient body, a glassy top highlight and
/// a coloured contact shadow — reads as a small object, not a flat badge.
class GlossyIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  const GlossyIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 54,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hsl = HSLColor.fromColor(color);
    final light = hsl
        .withLightness((hsl.lightness + 0.14).clamp(0.0, 0.9))
        .toColor();
    final deep = hsl
        .withLightness((hsl.lightness - 0.1).clamp(0.05, 1.0))
        .toColor();
    final radius = BorderRadius.circular(size * 0.34);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, color, deep],
          stops: const [0, 0.55, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isDark ? 0.45 : 0.35),
            blurRadius: 14,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Glassy upper highlight.
          Positioned(
            left: size * 0.08,
            right: size * 0.08,
            top: size * 0.05,
            height: size * 0.46,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(size * 0.3),
                  bottom: Radius.circular(size * 0.18),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.38),
                    Colors.white.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: Icon(
              icon,
              size: iconSize,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: deep.withValues(alpha: 0.6),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
