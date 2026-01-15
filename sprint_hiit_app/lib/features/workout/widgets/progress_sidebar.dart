import 'package:flutter/material.dart';
import '../models/rival.dart';

/// Chase Mode sidebar showing 4 levels progress
class ChaseProgressSidebar extends StatelessWidget {
  final List<Rival> rivals;
  final double userDistance;
  final int caughtCount;
  final Color accentColor;
  final Color accentLightColor;

  const ChaseProgressSidebar({
    super.key,
    required this.rivals,
    required this.userDistance,
    required this.caughtCount,
    required this.accentColor,
    required this.accentLightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      top: 20,
      bottom: 100,
      child: SizedBox(
        width: 35,
        child: Stack(
          children: [
            // Background track
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 3,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Level indicators
            ...rivals.asMap().entries.map((entry) {
              final index = entry.key;
              final rival = entry.value;
              final segmentHeight = 1.0 / rivals.length;
              final gap = rival.currentDistance - userDistance;

              return Positioned(
                bottom: index * segmentHeight * 100,
                left: 0,
                right: 0,
                height: segmentHeight * 100,
                child: Column(
                  children: [
                    // Progress fill
                    Expanded(
                      child: Container(
                        width: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: rival.isCaught
                              ? LinearGradient(
                                  colors: [accentColor, accentLightColor],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    // Level marker
                    Transform.translate(
                      offset: const Offset(-8, 0),
                      child: _LevelMarker(
                        rival: rival,
                        gap: gap,
                        accentColor: accentColor,
                      ),
                    ),
                  ],
                ),
              );
            }),

            // User position indicator
            Positioned(
              bottom: (caughtCount / rivals.length * 100).clamp(0, 95),
              left: 8,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.4),
                      blurRadius: 15,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelMarker extends StatelessWidget {
  final Rival rival;
  final double gap;
  final Color accentColor;

  const _LevelMarker({
    required this.rival,
    required this.gap,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: rival.isCaught ? accentColor : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: rival.isCaught ? accentColor : Colors.white.withOpacity(0.1),
        ),
      ),
      child: Center(
        child: rival.isCaught
            ? const Icon(Icons.check, size: 12, color: Color(0xFF0A0A0A))
            : Text(
                gap > 0 ? gap.ceil().toString() : '0',
                style: TextStyle(
                  fontFamily: 'DMmono',
                  fontSize: 8,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),
      ),
    );
  }
}

/// Surge Mode sidebar showing 4 levels
class SurgeProgressSidebar extends StatelessWidget {
  final List<Rival> rivals;
  final double userDistance;
  final Rival? nextTarget;
  final Color accentColor;
  final Color accentLightColor;

  const SurgeProgressSidebar({
    super.key,
    required this.rivals,
    required this.userDistance,
    required this.nextTarget,
    required this.accentColor,
    required this.accentLightColor,
  });

  @override
  Widget build(BuildContext context) {
    final reversedRivals = rivals.reversed.toList();

    return Positioned(
      left: 20,
      top: 20,
      bottom: 100,
      child: SizedBox(
        width: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < reversedRivals.length; i++) ...[
              _SurgeLevelIndicator(
                rival: reversedRivals[i],
                userDistance: userDistance,
                isNext: nextTarget?.id == reversedRivals[i].id,
                accentColor: accentColor,
                accentLightColor: accentLightColor,
              ),
              if (i < reversedRivals.length - 1)
                _ConnectorLine(
                  topCaught: reversedRivals[i].isCaught,
                  bottomCaught: i + 1 < reversedRivals.length
                      ? reversedRivals[i + 1].isCaught
                      : false,
                  accentColor: accentColor,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SurgeLevelIndicator extends StatelessWidget {
  final Rival rival;
  final double userDistance;
  final bool isNext;
  final Color accentColor;
  final Color accentLightColor;

  const _SurgeLevelIndicator({
    required this.rival,
    required this.userDistance,
    required this.isNext,
    required this.accentColor,
    required this.accentLightColor,
  });

  @override
  Widget build(BuildContext context) {
    final gap = rival.currentDistance - userDistance;

    return Column(
      children: [
        // Level box
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: rival.isCaught
                ? LinearGradient(
                    colors: [accentColor, accentLightColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: rival.isCaught
                ? null
                : isNext
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(10),
            border: rival.isCaught
                ? null
                : Border.all(
                    color: isNext
                        ? accentColor.withOpacity(0.5)
                        : Colors.white.withOpacity(0.08),
                  ),
          ),
          child: Center(
            child: rival.isCaught
                ? const Icon(Icons.check, size: 16, color: Color(0xFF09090B))
                : Text(
                    '${gap > 0 ? gap.toStringAsFixed(0) : '0'}m',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 10,
                      color: isNext ? accentColor : Colors.white.withOpacity(0.4),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),

        const SizedBox(height: 6),

        // Label
        Text(
          rival.name.split(' ').first.substring(0, 3),
          style: TextStyle(
            fontSize: 7,
            letterSpacing: 1,
            color: rival.isCaught ? accentColor : Colors.white.withOpacity(0.3),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ConnectorLine extends StatelessWidget {
  final bool topCaught;
  final bool bottomCaught;
  final Color accentColor;

  const _ConnectorLine({
    required this.topCaught,
    required this.bottomCaught,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            topCaught ? accentColor : Colors.white.withOpacity(0.1),
            bottomCaught ? accentColor : Colors.white.withOpacity(0.1),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}
