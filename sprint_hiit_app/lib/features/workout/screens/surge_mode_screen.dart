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

class SurgeModeScreen extends ConsumerStatefulWidget {
  const SurgeModeScreen({super.key});

  @override
  ConsumerState<SurgeModeScreen> createState() => _SurgeModeScreenState();
}

class _SurgeModeScreenState extends ConsumerState<SurgeModeScreen>
    with TickerProviderStateMixin {
  Timer? _simulationTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(workoutProvider.notifier).start();
      _startSimulation();
    });
  }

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
          mode: UIMode.surge,
          workoutState: ref.read(workoutProvider),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutProvider);

    if (state.phase == WorkoutPhase.complete) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onComplete());
    }

    return Scaffold(
      backgroundColor: SurgeColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Glow effect when doing well
            if (state.caughtCount >= 3)
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: SurgeColors.accent.withOpacity(0.1),
                      blurRadius: 60,
                    ),
                  ],
                ),
              ),

            // Status bar
            _buildStatusBar(state),

            // Main content
            Column(
              children: [
                const SizedBox(height: 50),
                Expanded(child: _buildPhaseContent(state)),
              ],
            ),

            // Progress sidebar
            if (state.phase == WorkoutPhase.sprint)
              SurgeProgressSidebar(
                rivals: state.rivals,
                userDistance: state.userDistance,
                nextTarget: state.nextTarget,
                accentColor: SurgeColors.accent,
                accentLightColor: SurgeColors.accentLight,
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
            'SURGE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 4,
              color: SurgeColors.accent,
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
        return const SizedBox();
    }
  }

  Widget _buildReadyPhase(WorkoutState state) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Levels preview
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: state.rivals.asMap().entries.map((entry) {
              final index = entry.key;
              return Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: SurgeColors.accent.withOpacity(0.3 + index * 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    entry.value.shortName,
                    style: TextStyle(
                      fontSize: 8,
                      color: SurgeColors.accent.withOpacity(0.4 + index * 0.2),
                      letterSpacing: 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 50),

          Text(
            '4 NIVELES',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 6,
              color: Colors.white.withOpacity(0.3),
            ),
          ),

          const SizedBox(height: 25),

          CountdownDisplay(
            count: state.timeLeft,
            fontFamily: 'JetBrainsMono',
          ),

          const SizedBox(height: 40),

          Text(
            'ALCANZALOS',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 6,
              color: SurgeColors.accent.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSprintPhase(WorkoutState state) {
    return Padding(
      padding: const EdgeInsets.only(left: 70),
      child: Column(
        children: [
          // Top info bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${state.currentSprint}/${state.totalSprints}',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.35),
                  ),
                ),
                CaughtDots(
                  rivals: state.rivals,
                  accentColor: SurgeColors.accent,
                ),
                Text(
                  '${state.elapsedTime}s',
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.35),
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
              accentColor: SurgeColors.accent,
              fontFamily: 'JetBrainsMono',
            )
          else if (state.allCaught)
            AllCaughtCard(accentColor: SurgeColors.accent),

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
                      color: state.allCaught ? SurgeColors.accent : null,
                      showGlow: state.allCaught,
                      fontFamily: 'JetBrainsMono',
                    ),
                    const SizedBox(height: 25),
                    StatusChip(
                      caughtCount: state.caughtCount,
                      accentColor: SurgeColors.accent,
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
                  accentColor: SurgeColors.accent,
                  showWarning: state.timeLeft <= 5,
                  fontFamily: 'JetBrainsMono',
                ),
                const SizedBox(width: 25),
                _PauseButton(
                  isPaused: state.isPaused,
                  accentColor: SurgeColors.accent,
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

          RestTimerDisplay(
            timeLeft: state.timeLeft,
            fontFamily: 'JetBrainsMono',
          ),

          const SizedBox(height: 45),

          // Results grid
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: state.rivals.map((rival) {
              return Container(
                width: 50,
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: rival.isCaught
                      ? SurgeColors.accent.withOpacity(0.2)
                      : Colors.white.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: rival.isCaught
                        ? SurgeColors.accent
                        : Colors.white.withOpacity(0.08),
                  ),
                ),
                child: Center(
                  child: rival.isCaught
                      ? Icon(Icons.check, color: SurgeColors.accent, size: 18)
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
          ),

          const SizedBox(height: 20),

          Text(
            '${state.caughtCount}/4 ALCANZADOS',
            style: TextStyle(
              fontSize: 12,
              color: state.caughtCount > 0
                  ? SurgeColors.accent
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
                  colors: [accentColor, SurgeColors.accentLight],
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
                  ? SurgeColors.background
                  : Colors.white.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }
}
