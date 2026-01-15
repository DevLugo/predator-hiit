import 'package:flutter/foundation.dart';
import '../../../core/constants/workout_config.dart';
import 'rival.dart';

/// Represents the complete state of a workout session
@immutable
class WorkoutState {
  final WorkoutPhase phase;
  final int currentSprint;
  final int totalSprints;
  final int timeLeft;
  final int elapsedTime;
  final bool isPaused;

  // User data
  final double currentSpeed; // km/h
  final double userDistance; // meters
  final double peakSpeed; // km/h (max of current sprint)
  final double sessionPeakSpeed; // km/h (max of entire session)
  final int heartRate; // BPM (if available)

  // Rivals
  final List<Rival> rivals;
  final int caughtCount;

  // Configuration
  final int sprintDuration;
  final int restDuration;
  final double headStartMeters;

  // Session stats
  final List<SprintResult> sprintResults;

  const WorkoutState({
    this.phase = WorkoutPhase.ready,
    this.currentSprint = 1,
    this.totalSprints = WorkoutConfig.defaultTotalSprints,
    this.timeLeft = WorkoutConfig.countdownDuration,
    this.elapsedTime = 0,
    this.isPaused = false,
    this.currentSpeed = 0,
    this.userDistance = 0,
    this.peakSpeed = 0,
    this.sessionPeakSpeed = 0,
    this.heartRate = 0,
    this.rivals = const [],
    this.caughtCount = 0,
    this.sprintDuration = WorkoutConfig.defaultSprintDuration,
    this.restDuration = WorkoutConfig.defaultRestDuration,
    this.headStartMeters = WorkoutConfig.headStartMeters,
    this.sprintResults = const [],
  });

  /// Get the next uncaught rival (nearest to user)
  Rival? get nextTarget {
    final uncaught = rivals
        .where((r) => !r.isCaught && r.currentDistance > userDistance)
        .toList();
    if (uncaught.isEmpty) return null;

    return uncaught.reduce((min, r) =>
        r.getGapFrom(userDistance) < min.getGapFrom(userDistance) ? r : min);
  }

  /// Check if all rivals have been caught
  bool get allCaught => caughtCount == rivals.length;

  /// Get progress percentage through current phase
  double get phaseProgress {
    if (phase == WorkoutPhase.sprint) {
      return elapsedTime / sprintDuration;
    } else if (phase == WorkoutPhase.rest) {
      return 1 - (timeLeft / restDuration);
    }
    return 0;
  }

  /// Get total session duration
  Duration get totalDuration {
    int seconds = 0;
    for (final result in sprintResults) {
      seconds += sprintDuration + restDuration;
    }
    if (phase == WorkoutPhase.sprint) {
      seconds += elapsedTime;
    }
    return Duration(seconds: seconds);
  }

  /// Create a copy with updated values
  WorkoutState copyWith({
    WorkoutPhase? phase,
    int? currentSprint,
    int? totalSprints,
    int? timeLeft,
    int? elapsedTime,
    bool? isPaused,
    double? currentSpeed,
    double? userDistance,
    double? peakSpeed,
    double? sessionPeakSpeed,
    int? heartRate,
    List<Rival>? rivals,
    int? caughtCount,
    int? sprintDuration,
    int? restDuration,
    double? headStartMeters,
    List<SprintResult>? sprintResults,
  }) {
    return WorkoutState(
      phase: phase ?? this.phase,
      currentSprint: currentSprint ?? this.currentSprint,
      totalSprints: totalSprints ?? this.totalSprints,
      timeLeft: timeLeft ?? this.timeLeft,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      isPaused: isPaused ?? this.isPaused,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      userDistance: userDistance ?? this.userDistance,
      peakSpeed: peakSpeed ?? this.peakSpeed,
      sessionPeakSpeed: sessionPeakSpeed ?? this.sessionPeakSpeed,
      heartRate: heartRate ?? this.heartRate,
      rivals: rivals ?? this.rivals,
      caughtCount: caughtCount ?? this.caughtCount,
      sprintDuration: sprintDuration ?? this.sprintDuration,
      restDuration: restDuration ?? this.restDuration,
      headStartMeters: headStartMeters ?? this.headStartMeters,
      sprintResults: sprintResults ?? this.sprintResults,
    );
  }

  /// Create initial state with configuration
  factory WorkoutState.initial({
    int totalSprints = WorkoutConfig.defaultTotalSprints,
    int sprintDuration = WorkoutConfig.defaultSprintDuration,
    int restDuration = WorkoutConfig.defaultRestDuration,
    List<Rival> rivals = const [],
  }) {
    return WorkoutState(
      totalSprints: totalSprints,
      sprintDuration: sprintDuration,
      restDuration: restDuration,
      timeLeft: WorkoutConfig.countdownDuration,
      rivals: rivals,
    );
  }
}

/// Result of a single sprint
@immutable
class SprintResult {
  final int sprintNumber;
  final double peakSpeed;
  final double avgSpeed;
  final double distanceCovered;
  final int rivalsCaught;
  final List<String> caughtRivalIds;
  final Duration duration;

  const SprintResult({
    required this.sprintNumber,
    required this.peakSpeed,
    required this.avgSpeed,
    required this.distanceCovered,
    required this.rivalsCaught,
    required this.caughtRivalIds,
    required this.duration,
  });

  factory SprintResult.fromWorkoutState(WorkoutState state) {
    return SprintResult(
      sprintNumber: state.currentSprint,
      peakSpeed: state.peakSpeed,
      avgSpeed: state.userDistance / (state.elapsedTime > 0 ? state.elapsedTime : 1) * 3.6,
      distanceCovered: state.userDistance,
      rivalsCaught: state.caughtCount,
      caughtRivalIds: state.rivals.where((r) => r.isCaught).map((r) => r.id).toList(),
      duration: Duration(seconds: state.elapsedTime),
    );
  }
}

/// Complete workout session summary
@immutable
class WorkoutSession {
  final String id;
  final DateTime date;
  final int totalSprints;
  final int completedSprints;
  final double peakSpeed;
  final double avgSpeed;
  final int totalRivalsCaught;
  final List<SprintResult> sprints;
  final Duration totalDuration;

  const WorkoutSession({
    required this.id,
    required this.date,
    required this.totalSprints,
    required this.completedSprints,
    required this.peakSpeed,
    required this.avgSpeed,
    required this.totalRivalsCaught,
    required this.sprints,
    required this.totalDuration,
  });

  factory WorkoutSession.fromWorkoutState(WorkoutState state, String id) {
    double totalSpeed = 0;
    int totalCaught = 0;

    for (final sprint in state.sprintResults) {
      totalSpeed += sprint.avgSpeed;
      totalCaught += sprint.rivalsCaught;
    }

    return WorkoutSession(
      id: id,
      date: DateTime.now(),
      totalSprints: state.totalSprints,
      completedSprints: state.sprintResults.length,
      peakSpeed: state.sessionPeakSpeed,
      avgSpeed: state.sprintResults.isNotEmpty
          ? totalSpeed / state.sprintResults.length
          : 0,
      totalRivalsCaught: totalCaught,
      sprints: state.sprintResults,
      totalDuration: state.totalDuration,
    );
  }
}
