import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/workout_config.dart';
import '../models/workout_state.dart';
import '../providers/workout_provider.dart';
import '../widgets/caught_indicator.dart';
import '../widgets/progress_sidebar.dart';
import '../widgets/rival_card.dart';
import '../widgets/speed_display.dart';
import '../widgets/timer_display.dart';
import '../../results/screens/results_screen.dart';

class ChaseModeScreen extends ConsumerStatefulWidget {
  const ChaseModeScreen({super.key});

  @override
  ConsumerState<ChaseModeScreen> createState() => _ChaseModeScreenState();
}

class _ChaseModeScreenState extends ConsumerState<ChaseModeScreen>
    with TickerProviderStateMixin {
  Timer? _simulationTimer;

  @override
  void initState() {
    super.initState();
    // Start workout after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(workoutProvider.notifier).start();
      _startSimulation(); // For testing without GPS
    });
  }

  // Simulate speed changes for testing
  void _startSimulation() {
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final state = ref.read(workoutProvider);
      if (state.phase == WorkoutPhase.sprint && !state.isPaused) {
        final progress = state.elapsedTime / state.sprintDuration;

        double speed;
        if (progress < 0.12) {
          speed = 9 + (progress / 0.12) * 19.8;
        } else if (progress < 0.5) {
          speed = 27.4 + (5.76 * (0.5 - progress.abs()));
        } else {
          speed = 29.5 - (progress - 0.5) * 5.4;
        }

        ref.read(workoutProvider.notifier).simulateSpeed(speed);
      }
    });
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  void _onComplete() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ResultsScreen(
          mode: UIMode.chase,
          workoutState: ref.read(workoutProvider),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutProvider);

    // Navigate to results when complete
    if (state.phase == WorkoutPhase.complete) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onComplete());
    }

    return Scaffold(
      backgroundColor: state.caughtCount >= 3
          ? const Color(0xFF0F0D08)
          : ChaseColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Background glow when doing well
            if (state.caughtCount >= 3)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 300,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topCenter,
                      radius: 1,
                      colors: [
                        ChaseColors.accent.withOpacity(0.03),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

            // Status bar
            _buildStatusBar(state),

            // Main content
            Column(
              children: [
                const SizedBox(height: 50), // Status bar height
                Expanded(
                  child: _buildPhaseContent(state),
                ),
              ],
            ),

            // Progress sidebar (only during sprint)
            if (state.phase == WorkoutPhase.sprint)
              ChaseProgressSidebar(
                rivals: state.rivals,
                userDistance: state.userDistance,
                caughtCount: state.caughtCount,
                accentColor: ChaseColors.accent,
                accentLightColor: ChaseColors.accentLight,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(WorkoutState state) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '9:41',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
          Text(
            'CHASE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 4,
              color: ChaseColors.accent.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '●●●○',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseContent(WorkoutState state) {
    switch (state.phase) {
      case WorkoutPhase.ready:
        return _buildReadyPhase(state);
      case WorkoutPhase.sprint:
        return _buildSprintPhase(state);
      case WorkoutPhase.rest:
        return _buildRestPhase(state);
      case WorkoutPhase.complete:
        return const SizedBox(); // Will navigate away
    }
  }

  Widget _buildReadyPhase(WorkoutState state) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Rivals preview
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: state.rivals.asMap().entries.map((entry) {
              final index = entry.key;
              return Container(
                width: 45,
                height: 45,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: ChaseColors.accent.withOpacity(0.2 + index * 0.15),
                  ),
                ),
                child: Center(
                  child: Text(
                    entry.value.shortName,
                    style: TextStyle(
                      fontSize: 8,
                      color: ChaseColors.accent.withOpacity(0.4 + index * 0.2),
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 50),

          Text(
            '4 OBJETIVOS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 6,
              color: Colors.white.withOpacity(0.3),
            ),
          ),

          const SizedBox(height: 25),

          CountdownDisplay(count: state.timeLeft),

          const SizedBox(height: 40),

          Text(
            'ALCANZALOS',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 8,
              color: ChaseColors.accent.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSprintPhase(WorkoutState state) {
    return Padding(
      padding: const EdgeInsets.only(left: 55), // Space for sidebar
      child: Column(
        children: [
          // Top bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${state.currentSprint}/${state.totalSprints}',
                  style: TextStyle(
                    fontFamily: 'DMmono',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                CaughtDots(
                  rivals: state.rivals,
                  accentColor: ChaseColors.accent,
                ),
                Text(
                  '${state.elapsedTime}s',
                  style: TextStyle(
                    fontFamily: 'DMmono',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ),

          // Target card or all caught
          if (state.nextTarget != null)
            RivalCard(
              rival: state.nextTarget!,
              userDistance: state.userDistance,
              accentColor: ChaseColors.accent,
            )
          else if (state.allCaught)
            AllCaughtCard(accentColor: ChaseColors.accent),

          // Speed display
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SpeedDisplay(
                      speed: state.currentSpeed,
                      color: state.allCaught ? ChaseColors.accent : null,
                      showGlow: state.allCaught,
                    ),
                    const SizedBox(height: 25),
                    StatusChip(
                      caughtCount: state.caughtCount,
                      accentColor: ChaseColors.accent,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom controls
          Padding(
            padding: const EdgeInsets.only(right: 25, bottom: 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TimerDisplay(
                  timeLeft: state.timeLeft,
                  accentColor: ChaseColors.accent,
                  showWarning: state.timeLeft <= 5,
                ),
                const SizedBox(width: 25),
                _PauseButton(
                  isPaused: state.isPaused,
                  accentColor: ChaseColors.accent,
                  onTap: () =>
                      ref.read(workoutProvider.notifier).togglePause(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestPhase(WorkoutState state) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'RECUPERANDO',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 5,
              color: Colors.white.withOpacity(0.25),
            ),
          ),

          const SizedBox(height: 25),

          RestTimerDisplay(timeLeft: state.timeLeft),

          const SizedBox(height: 45),

          RivalResultsGrid(
            rivals: state.rivals,
            accentColor: ChaseColors.accent,
          ),

          const SizedBox(height: 20),

          Text(
            '${state.caughtCount}/4 ALCANZADOS',
            style: TextStyle(
              fontSize: 12,
              color: state.caughtCount > 0
                  ? ChaseColors.accent
                  : Colors.white.withOpacity(0.4),
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  final bool isPaused;
  final Color accentColor;
  final VoidCallback onTap;

  const _PauseButton({
    required this.isPaused,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isPaused
              ? LinearGradient(
                  colors: [accentColor, ChaseColors.accentDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          border: isPaused
              ? null
              : Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Center(
          child: Text(
            isPaused ? '▶' : '❚❚',
            style: TextStyle(
              fontSize: 14,
              color: isPaused
                  ? ChaseColors.background
                  : Colors.white.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }
}
