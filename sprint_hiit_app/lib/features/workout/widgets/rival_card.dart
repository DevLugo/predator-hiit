import 'package:flutter/material.dart';
import '../models/rival.dart';

/// Card showing next target rival
class RivalCard extends StatelessWidget {
  final Rival rival;
  final double userDistance;
  final Color accentColor;
  final String fontFamily;

  const RivalCard({
    super.key,
    required this.rival,
    required this.userDistance,
    required this.accentColor,
    this.fontFamily = 'DMmono',
  });

  @override
  Widget build(BuildContext context) {
    final gap = (rival.currentDistance - userDistance).clamp(0.0, double.infinity);
    final progressPercent = (1 - (gap / 15)).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accentColor.withOpacity(0.15),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left side - Rival info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SIGUIENTE',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 3,
                      color: accentColor.withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rival.name,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${rival.speedKmh.toStringAsFixed(1)} km/h',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ],
              ),

              // Right side - Distance
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${gap.toStringAsFixed(1)}m',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 34,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'DISTANCIA',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 2,
                      color: Colors.white.withOpacity(0.35),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Progress bar
          Container(
            height: 2,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(1),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressPercent,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentColor, accentColor.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card showing all rivals caught message
class AllCaughtCard extends StatelessWidget {
  final Color accentColor;

  const AllCaughtCard({
    super.key,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.1),
            accentColor.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accentColor.withOpacity(0.4),
        ),
      ),
      child: Text(
        '✓ TODOS ALCANZADOS',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          color: accentColor,
          letterSpacing: 4,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
