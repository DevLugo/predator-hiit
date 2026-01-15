import 'package:flutter/material.dart';
import '../models/rival.dart';

/// Dots showing caught status
class CaughtDots extends StatelessWidget {
  final List<Rival> rivals;
  final Color accentColor;

  const CaughtDots({
    super.key,
    required this.rivals,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: rivals.map((rival) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: rival.isCaught ? accentColor : Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
        );
      }).toList(),
    );
  }
}

/// Status chip showing current level
class StatusChip extends StatelessWidget {
  final int caughtCount;
  final Color accentColor;

  const StatusChip({
    super.key,
    required this.caughtCount,
    required this.accentColor,
  });

  String get statusText {
    switch (caughtCount) {
      case 0:
        return 'PERSIGUIENDO';
      case 1:
        return '● AMATEUR';
      case 2:
        return '●● TU MEJOR';
      case 3:
        return '●●● PRO';
      case 4:
        return '●●●● ELITE';
      default:
        return 'PERSIGUIENDO';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: caughtCount > 0
              ? accentColor.withOpacity(0.3)
              : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 2,
          color: caughtCount > 0 ? accentColor : Colors.white.withOpacity(0.4),
        ),
      ),
    );
  }
}

/// Grid showing rival results (for rest/complete phases)
class RivalResultsGrid extends StatelessWidget {
  final List<Rival> rivals;
  final Color accentColor;

  const RivalResultsGrid({
    super.key,
    required this.rivals,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: rivals.map((rival) {
        return Container(
          width: 48,
          height: 48,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: rival.isCaught
                ? accentColor.withOpacity(0.2)
                : Colors.white.withOpacity(0.02),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: rival.isCaught ? accentColor : Colors.white.withOpacity(0.08),
            ),
          ),
          child: Center(
            child: rival.isCaught
                ? Icon(Icons.check, color: accentColor, size: 16)
                : Text(
                    rival.shortName,
                    style: TextStyle(
                      fontSize: 8,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
          ),
        );
      }).toList(),
    );
  }
}

/// Result badges for completion screen
class ResultBadges extends StatelessWidget {
  final List<Rival> rivals;
  final Color accentColor;
  final Color accentLightColor;

  const ResultBadges({
    super.key,
    required this.rivals,
    required this.accentColor,
    required this.accentLightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: rivals.map((rival) {
        return Container(
          width: 44,
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            gradient: rival.isCaught
                ? LinearGradient(
                    colors: [accentColor, accentLightColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: rival.isCaught ? null : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(10),
            border: rival.isCaught
                ? null
                : Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: rival.isCaught
              ? const Center(
                  child: Icon(Icons.check, color: Color(0xFF0A0A0A), size: 18),
                )
              : null,
        );
      }).toList(),
    );
  }
}
