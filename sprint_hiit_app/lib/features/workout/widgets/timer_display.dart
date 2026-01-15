import 'package:flutter/material.dart';

/// Timer display widget with countdown
class TimerDisplay extends StatelessWidget {
  final int timeLeft;
  final Color accentColor;
  final bool showWarning;
  final String fontFamily;

  const TimerDisplay({
    super.key,
    required this.timeLeft,
    required this.accentColor,
    this.showWarning = false,
    this.fontFamily = 'DMmono',
  });

  @override
  Widget build(BuildContext context) {
    final isWarning = showWarning || timeLeft <= 5;

    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 200),
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: 42,
        fontWeight: FontWeight.w400,
        color: isWarning ? accentColor : Colors.white.withOpacity(0.4),
      ),
      child: Text('$timeLeft'),
    );
  }
}

/// Large countdown display for ready phase
class CountdownDisplay extends StatelessWidget {
  final int count;
  final String fontFamily;

  const CountdownDisplay({
    super.key,
    required this.count,
    this.fontFamily = 'DMmono',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(count),
      tween: Tween(begin: 1.15, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Text(
            '$count',
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 160,
              fontWeight: FontWeight.w400,
              color: Colors.white.withOpacity(0.9),
              height: 0.85,
            ),
          ),
        );
      },
    );
  }
}

/// Rest phase timer display
class RestTimerDisplay extends StatelessWidget {
  final int timeLeft;
  final String fontFamily;

  const RestTimerDisplay({
    super.key,
    required this.timeLeft,
    this.fontFamily = 'DMmono',
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '$timeLeft',
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: 85,
        color: Colors.white.withOpacity(0.3),
      ),
    );
  }
}
