import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/workout_config.dart';
import '../../workout/models/workout_state.dart';
import '../../workout/providers/workout_provider.dart';
import '../../home/screens/home_screen.dart';

class ResultsScreen extends ConsumerWidget {
  final UIMode mode;
  final WorkoutState workoutState;

  const ResultsScreen({
    super.key,
    required this.mode,
    required this.workoutState,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isChaseMode = mode == UIMode.chase;
    final accentColor = isChaseMode ? ChaseColors.accent : SurgeColors.accent;
    final accentLight =
        isChaseMode ? ChaseColors.accentLight : SurgeColors.accentLight;
    final backgroundColor =
        isChaseMode ? ChaseColors.background : SurgeColors.background;

    final totalCaught = workoutState.sprintResults
        .fold<int>(0, (sum, r) => sum + r.rivalsCaught);
    final totalPossible = workoutState.sprintResults.length * 4;
    final catchPercentage = totalPossible > 0
        ? (totalCaught / totalPossible * 100).toInt()
        : 0;

    String resultMessage;
    if (catchPercentage >= 90) {
      resultMessage = 'PERFECTO';
    } else if (catchPercentage >= 70) {
      resultMessage = 'EXCELENTE';
    } else if (catchPercentage >= 50) {
      resultMessage = 'BIEN';
    } else {
      resultMessage = 'SIGUE INTENTANDO';
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Result badges
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: workoutState.rivals.map((rival) {
                  final wasCaught = workoutState.sprintResults.any(
                    (r) => r.caughtRivalIds.contains(rival.id),
                  );
                  return Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      gradient: wasCaught
                          ? LinearGradient(
                              colors: [accentColor, accentLight],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: wasCaught ? null : Colors.white.withOpacity(0.03),
                      borderRadius: BorderRadius.circular(10),
                      border: wasCaught
                          ? null
                          : Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: wasCaught
                        ? const Center(
                            child: Icon(Icons.check,
                                color: Color(0xFF0A0A0A), size: 18),
                          )
                        : null,
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              // Main result text
              Text(
                resultMessage,
                style: TextStyle(
                  fontSize: 24,
                  letterSpacing: 6,
                  color: catchPercentage >= 50
                      ? accentColor
                      : Colors.white.withOpacity(0.6),
                  fontWeight: FontWeight.w300,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '$totalCaught/$totalPossible objetivos alcanzados',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),

              const SizedBox(height: 50),

              // Stats grid
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'VELOCIDAD MAX',
                      value: workoutState.sessionPeakSpeed.toStringAsFixed(1),
                      unit: 'km/h',
                      accentColor: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'SPRINTS',
                      value: '${workoutState.sprintResults.length}',
                      unit: '/${workoutState.totalSprints}',
                      accentColor: accentColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'TIEMPO TOTAL',
                      value: _formatDuration(workoutState.totalDuration),
                      unit: '',
                      accentColor: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'EFICIENCIA',
                      value: '$catchPercentage',
                      unit: '%',
                      accentColor: accentColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Sprint breakdown
              Text(
                'DETALLE POR SPRINT',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 4,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: ListView.builder(
                  itemCount: workoutState.sprintResults.length,
                  itemBuilder: (context, index) {
                    final sprint = workoutState.sprintResults[index];
                    return _SprintResultCard(
                      sprintNumber: sprint.sprintNumber,
                      peakSpeed: sprint.peakSpeed,
                      rivalsCaught: sprint.rivalsCaught,
                      accentColor: accentColor,
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(workoutProvider.notifier).reset();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                              builder: (context) => const HomeScreen()),
                          (route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: accentColor,
                        side: BorderSide(color: accentColor.withOpacity(0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'INICIO',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(workoutProvider.notifier).reset();
                        ref.read(workoutProvider.notifier).initialize();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: backgroundColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'OTRA VEZ',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color accentColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 2,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'DMmono',
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                  color: accentColor,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SprintResultCard extends StatelessWidget {
  final int sprintNumber;
  final double peakSpeed;
  final int rivalsCaught;
  final Color accentColor;

  const _SprintResultCard({
    required this.sprintNumber,
    required this.peakSpeed,
    required this.rivalsCaught,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$sprintNumber',
                style: TextStyle(
                  fontFamily: 'DMmono',
                  fontSize: 14,
                  color: accentColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Sprint $sprintNumber',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${peakSpeed.toStringAsFixed(1)} km/h',
                style: TextStyle(
                  fontFamily: 'DMmono',
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              Text(
                '$rivalsCaught/4 cazados',
                style: TextStyle(
                  fontSize: 10,
                  color: rivalsCaught > 0
                      ? accentColor
                      : Colors.white.withOpacity(0.3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
