import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/rivals.dart';
import '../../../core/constants/workout_config.dart';
import '../../../services/audio_service.dart';
import '../../../services/gps_service.dart';
import '../../../services/haptic_service.dart';
import '../../../services/storage_service.dart';
import '../models/rival.dart';
import '../models/workout_state.dart';

/// Workout state provider
final workoutProvider = StateNotifierProvider<WorkoutNotifier, WorkoutState>((ref) {
  return WorkoutNotifier();
});

/// Settings providers
final uiModeProvider = StateProvider<UIMode>((ref) => UIMode.chase);
final audioEnabledProvider = StateProvider<bool>((ref) => true);
final hapticsEnabledProvider = StateProvider<bool>((ref) => true);

/// Workout state notifier
class WorkoutNotifier extends StateNotifier<WorkoutState> {
  WorkoutNotifier() : super(const WorkoutState());

  final GpsService _gpsService = GpsService();
  final AudioService _audioService = AudioService();
  final HapticService _hapticService = HapticService();
  final StorageService _storageService = StorageService();

  Timer? _timer;
  Timer? _gpsTimer;
  StreamSubscription<double>? _speedSubscription;

  bool _audioEnabled = true;
  bool _hapticsEnabled = true;
  int _lastSpeedAnnounceTime = 0;
  String? _lastAnnouncedRival;

  /// Initialize workout with configuration
  Future<void> initialize({
    int? totalSprints,
    int? sprintDuration,
    int? restDuration,
    bool audioEnabled = true,
    bool hapticsEnabled = true,
  }) async {
    _audioEnabled = audioEnabled;
    _hapticsEnabled = hapticsEnabled;

    // Get personal best from storage
    final personalBest = await _storageService.getPersonalBestSpeed();
    final rivals = RivalsConfig.getDefaultRivals(personalBestSpeed: personalBest);

    // Initialize rivals with head start
    final initializedRivals = rivals.map((r) =>
        r.initializeWithHeadStart(WorkoutConfig.headStartMeters)).toList();

    state = WorkoutState.initial(
      totalSprints: totalSprints ?? await _storageService.getTotalSprintsSetting(),
      sprintDuration: sprintDuration ?? await _storageService.getSprintDuration(),
      restDuration: restDuration ?? await _storageService.getRestDuration(),
      rivals: initializedRivals,
    );

    // Initialize services
    await _audioService.initialize();
    await _hapticService.initialize();
  }

  /// Start the workout
  Future<void> start() async {
    // Start GPS tracking
    try {
      await _gpsService.startTracking();
      _startSpeedListener();
    } catch (e) {
      // Continue without GPS for simulation/testing
    }

    // Start countdown
    _startTimer();
  }

  /// Listen to speed updates
  void _startSpeedListener() {
    _speedSubscription?.cancel();
    _speedSubscription = _gpsService.speedStream.listen((speedKmh) {
      if (state.phase == WorkoutPhase.sprint && !state.isPaused) {
        _updateSpeed(speedKmh);
      }
    });
  }

  /// Update speed and related state
  void _updateSpeed(double speedKmh) {
    final userSpeedMs = speedKmh / 3.6;
    final deltaTime = 0.5; // GPS update interval

    // Calculate new user distance
    final newUserDistance = state.userDistance + (userSpeedMs * deltaTime);

    // Update rivals
    final updatedRivals = state.rivals.map((rival) {
      var updated = rival.updatePosition(deltaTime);
      updated = updated.checkCaught(newUserDistance);
      return updated;
    }).toList();

    // Count caught rivals
    final newCaughtCount = updatedRivals.where((r) => r.isCaught).length;
    final previousCaughtCount = state.caughtCount;

    // Check for newly caught rivals
    if (newCaughtCount > previousCaughtCount) {
      _onRivalCaught(updatedRivals, newCaughtCount);
    }

    // Update peak speed
    final newPeakSpeed = speedKmh > state.peakSpeed ? speedKmh : state.peakSpeed;
    final newSessionPeak = speedKmh > state.sessionPeakSpeed ? speedKmh : state.sessionPeakSpeed;

    // Update proximity feedback
    final nextTarget = _findNextTarget(updatedRivals, newUserDistance);
    if (nextTarget != null && _hapticsEnabled) {
      final gap = nextTarget.getGapFrom(newUserDistance);
      if (gap > 0 && gap < WorkoutConfig.proximityFar) {
        _hapticService.startProximityFeedback(gap);
        _announceProximity(nextTarget, gap);
      }
    }

    state = state.copyWith(
      currentSpeed: speedKmh,
      userDistance: newUserDistance,
      peakSpeed: newPeakSpeed,
      sessionPeakSpeed: newSessionPeak,
      rivals: updatedRivals,
      caughtCount: newCaughtCount,
    );
  }

  /// Find next uncaught rival
  Rival? _findNextTarget(List<Rival> rivals, double userDistance) {
    final uncaught = rivals.where((r) => !r.isCaught && r.currentDistance > userDistance).toList();
    if (uncaught.isEmpty) return null;
    return uncaught.reduce((min, r) =>
        r.getGapFrom(userDistance) < min.getGapFrom(userDistance) ? r : min);
  }

  /// Handle rival caught event
  void _onRivalCaught(List<Rival> rivals, int caughtCount) {
    final caughtRival = rivals.lastWhere((r) => r.isCaught);

    if (_audioEnabled) {
      _audioService.announceRivalCaught(
        caughtRival.name,
        caughtCount,
        rivals.length,
      );
    }

    if (_hapticsEnabled) {
      _hapticService.rivalCaughtPattern();
      _hapticService.stopProximityFeedback();
    }

    // Check if all caught
    if (caughtCount == rivals.length) {
      if (_audioEnabled) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _audioService.announceAllCaught();
        });
      }
      if (_hapticsEnabled) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _hapticService.allCaughtPattern();
        });
      }
    }
  }

  /// Announce proximity to rival
  void _announceProximity(Rival rival, double gap) {
    if (!_audioEnabled) return;
    if (_lastAnnouncedRival == rival.id && gap > 5) return;

    if (gap < 10) {
      _audioService.announceRivalProximity(rival.name, gap);
      _lastAnnouncedRival = rival.id;
    }
  }

  /// Start main timer
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _onTimerTick();
    });
  }

  /// Handle timer tick
  void _onTimerTick() {
    if (state.isPaused) return;

    final newTimeLeft = state.timeLeft - 1;

    if (state.phase == WorkoutPhase.ready) {
      // Countdown phase
      if (_audioEnabled && newTimeLeft > 0) {
        _audioService.playCountdown(newTimeLeft);
      }
      if (_hapticsEnabled) {
        _hapticService.countdownPulse();
      }

      if (newTimeLeft <= 0) {
        _startSprint();
      } else {
        state = state.copyWith(timeLeft: newTimeLeft);
      }
    } else if (state.phase == WorkoutPhase.sprint) {
      // Sprint phase
      final newElapsed = state.elapsedTime + 1;

      // Announce speed periodically
      if (_audioEnabled &&
          newElapsed - _lastSpeedAnnounceTime >= WorkoutConfig.speedUpdateInterval) {
        _audioService.announceSpeed(state.currentSpeed);
        _lastSpeedAnnounceTime = newElapsed;
      }

      // Half time announcement
      if (_audioEnabled && newElapsed == state.sprintDuration ~/ 2) {
        _audioService.announceHalfTime(state.caughtCount);
      }

      // Time warnings
      if (newTimeLeft <= WorkoutConfig.criticalTimeThreshold) {
        if (_audioEnabled) {
          _audioService.announceTimeWarning(newTimeLeft);
        }
        if (_hapticsEnabled) {
          _hapticService.countdownPulse();
        }
      } else if (newTimeLeft == WorkoutConfig.warningTimeThreshold && _audioEnabled) {
        _audioService.announceTimeWarning(newTimeLeft);
      }

      if (newTimeLeft <= 0) {
        _endSprint();
      } else {
        state = state.copyWith(
          timeLeft: newTimeLeft,
          elapsedTime: newElapsed,
        );
      }
    } else if (state.phase == WorkoutPhase.rest) {
      // Rest phase
      if (newTimeLeft <= 0) {
        _startNextSprint();
      } else {
        state = state.copyWith(timeLeft: newTimeLeft);
      }
    }
  }

  /// Start sprint phase
  void _startSprint() {
    _lastSpeedAnnounceTime = 0;
    _lastAnnouncedRival = null;

    // Initialize rivals with head start
    final initializedRivals = state.rivals.map((r) =>
        r.initializeWithHeadStart(state.headStartMeters)).toList();

    state = state.copyWith(
      phase: WorkoutPhase.sprint,
      timeLeft: state.sprintDuration,
      elapsedTime: 0,
      userDistance: 0,
      peakSpeed: 0,
      caughtCount: 0,
      rivals: initializedRivals,
    );

    if (_audioEnabled) {
      _audioService.announceSprintStart(state.rivals.length);
    }
    if (_hapticsEnabled) {
      _hapticService.sprintStartPattern();
    }
  }

  /// End current sprint
  void _endSprint() {
    _hapticService.stopProximityFeedback();

    // Save sprint result
    final result = SprintResult.fromWorkoutState(state);
    final updatedResults = [...state.sprintResults, result];

    if (_audioEnabled) {
      _audioService.announceSprintEnd(state.caughtCount, state.rivals.length);
    }
    if (_hapticsEnabled) {
      _hapticService.sprintEndPattern();
    }

    // Check if workout is complete
    if (state.currentSprint >= state.totalSprints) {
      _completeWorkout(updatedResults);
    } else {
      // Start rest phase
      state = state.copyWith(
        phase: WorkoutPhase.rest,
        timeLeft: state.restDuration,
        sprintResults: updatedResults,
      );

      if (_audioEnabled) {
        _audioService.announceRest(state.restDuration);
      }
    }
  }

  /// Start next sprint
  void _startNextSprint() {
    state = state.copyWith(
      phase: WorkoutPhase.ready,
      currentSprint: state.currentSprint + 1,
      timeLeft: WorkoutConfig.countdownDuration,
    );
  }

  /// Complete workout
  void _completeWorkout(List<SprintResult> results) {
    state = state.copyWith(
      phase: WorkoutPhase.complete,
      sprintResults: results,
    );

    // Save to storage
    _saveWorkoutResults();

    // Announce completion
    final totalCaught = results.fold<int>(0, (sum, r) => sum + r.rivalsCaught);
    final totalPossible = results.length * state.rivals.length;

    if (_audioEnabled) {
      _audioService.announceWorkoutComplete(totalCaught, totalPossible);
    }

    // Check for new record
    if (state.sessionPeakSpeed > 0) {
      _checkNewRecord();
    }
  }

  /// Check and announce new record
  Future<void> _checkNewRecord() async {
    final previousBest = await _storageService.getPersonalBestSpeed();
    if (state.sessionPeakSpeed > previousBest) {
      await _storageService.setPersonalBestSpeed(state.sessionPeakSpeed);
      if (_audioEnabled) {
        _audioService.announceNewRecord(state.sessionPeakSpeed);
      }
      if (_hapticsEnabled) {
        _hapticService.newRecordPattern();
      }
    }
  }

  /// Save workout results
  Future<void> _saveWorkoutResults() async {
    final totalCaught = state.sprintResults.fold<int>(0, (sum, r) => sum + r.rivalsCaught);
    await _storageService.saveWorkoutSummary(
      sprintsCompleted: state.sprintResults.length,
      rivalsCaught: totalCaught,
      peakSpeed: state.sessionPeakSpeed,
    );
  }

  /// Pause workout
  void pause() {
    state = state.copyWith(isPaused: true);
    _hapticService.stopProximityFeedback();
  }

  /// Resume workout
  void resume() {
    state = state.copyWith(isPaused: false);
  }

  /// Toggle pause
  void togglePause() {
    if (state.isPaused) {
      resume();
    } else {
      pause();
    }
  }

  /// Reset workout
  void reset() {
    _timer?.cancel();
    _gpsTimer?.cancel();
    _speedSubscription?.cancel();
    _gpsService.stopTracking();
    _hapticService.stopProximityFeedback();
    _audioService.stop();

    state = const WorkoutState();
  }

  /// Simulate speed for testing (when GPS not available)
  void simulateSpeed(double speedKmh) {
    if (state.phase == WorkoutPhase.sprint && !state.isPaused) {
      _updateSpeed(speedKmh);
    }
  }

  @override
  void dispose() {
    reset();
    super.dispose();
  }
}
