import 'package:flutter/material.dart';

/// Large speed display widget
class SpeedDisplay extends StatelessWidget {
  final double speed;
  final Color? color;
  final bool showGlow;
  final String fontFamily;

  const SpeedDisplay({
    super.key,
    required this.speed,
    this.color,
    this.showGlow = false,
    this.fontFamily = 'DMmono',
  });

  @override
  Widget build(BuildContext context) {
    final displayColor = color ?? Colors.white;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label
        Text(
          'VELOCIDAD',
          style: TextStyle(
            fontSize: 9,
            letterSpacing: 5,
            color: Colors.white.withOpacity(0.25),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),

        // Speed number
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 95,
            fontWeight: FontWeight.w400,
            color: displayColor,
            letterSpacing: -5,
            height: 0.9,
            shadows: showGlow
                ? [
                    Shadow(
                      color: displayColor.withOpacity(0.5),
                      blurRadius: 40,
                    ),
                  ]
                : null,
          ),
          child: Text(speed.toStringAsFixed(1)),
        ),

        const SizedBox(height: 8),

        // Unit
        Text(
          'KM/H',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 6,
            color: Colors.white.withOpacity(0.2),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Compact speed display for secondary use
class SpeedDisplayCompact extends StatelessWidget {
  final double speed;
  final String label;
  final Color? color;

  const SpeedDisplayCompact({
    super.key,
    required this.speed,
    this.label = '',
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 3,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          speed.toStringAsFixed(1),
          style: TextStyle(
            fontFamily: 'DMmono',
            fontSize: 28,
            fontWeight: FontWeight.w500,
            color: color ?? Colors.white,
          ),
        ),
        Text(
          'km/h',
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.3),
          ),
        ),
      ],
    );
  }
}
