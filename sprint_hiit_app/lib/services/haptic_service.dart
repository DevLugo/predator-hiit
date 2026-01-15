import 'dart:async';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import '../core/constants/workout_config.dart';

/// Haptic Service for vibration feedback
class HapticService {
  static final HapticService _instance = HapticService._internal();
  factory HapticService() => _instance;
  HapticService._internal();

  bool _hasVibrator = false;
  bool _hasAmplitudeControl = false;
  Timer? _proximityTimer;
  bool _isProximityActive = false;

  /// Initialize the haptic service
  Future<void> initialize() async {
    _hasVibrator = await Vibration.hasVibrator() ?? false;
    _hasAmplitudeControl = await Vibration.hasAmplitudeControl() ?? false;
  }

  /// Check if haptics are available
  bool get isAvailable => _hasVibrator;

  /// Light tap feedback
  Future<void> lightTap() async {
    if (!_hasVibrator) return;
    HapticFeedback.lightImpact();
  }

  /// Medium tap feedback
  Future<void> mediumTap() async {
    if (!_hasVibrator) return;
    HapticFeedback.mediumImpact();
  }

  /// Heavy tap feedback
  Future<void> heavyTap() async {
    if (!_hasVibrator) return;
    HapticFeedback.heavyImpact();
  }

  /// Selection click feedback
  Future<void> selectionClick() async {
    if (!_hasVibrator) return;
    HapticFeedback.selectionClick();
  }

  /// Countdown pattern - single pulse per second
  Future<void> countdownPulse() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(duration: 100);
  }

  /// Sprint start pattern - strong burst
  Future<void> sprintStartPattern() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(
      pattern: [0, 200, 100, 200],
      intensities: _hasAmplitudeControl ? [0, 255, 0, 255] : null,
    );
  }

  /// Rival caught pattern - success feedback
  Future<void> rivalCaughtPattern() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(
      pattern: [0, 300, 100, 150, 100, 150],
      intensities: _hasAmplitudeControl ? [0, 255, 0, 200, 0, 200] : null,
    );
  }

  /// New record pattern - celebration feedback
  Future<void> newRecordPattern() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(
      pattern: [0, 200, 100, 200, 100, 200, 100, 400],
      intensities: _hasAmplitudeControl ? [0, 255, 0, 255, 0, 255, 0, 255] : null,
    );
  }

  /// Warning pattern - alert feedback
  Future<void> warningPattern() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(
      pattern: [0, 400, 200, 400],
      intensities: _hasAmplitudeControl ? [0, 200, 0, 200] : null,
    );
  }

  /// Sprint end pattern
  Future<void> sprintEndPattern() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(
      pattern: [0, 500],
      intensities: _hasAmplitudeControl ? [0, 180] : null,
    );
  }

  /// All caught pattern - big success
  Future<void> allCaughtPattern() async {
    if (!_hasVibrator) return;
    await Vibration.vibrate(
      pattern: [0, 200, 100, 200, 100, 200, 100, 200, 100, 500],
      intensities: _hasAmplitudeControl
        ? [0, 255, 0, 255, 0, 255, 0, 255, 0, 255]
        : null,
    );
  }

  /// Start proximity feedback based on distance to rival
  /// Vibration intensity increases as user gets closer
  void startProximityFeedback(double distanceMeters) {
    if (!_hasVibrator || _isProximityActive) return;

    _isProximityActive = true;
    _updateProximityFeedback(distanceMeters);
  }

  /// Update proximity feedback with new distance
  void updateProximityFeedback(double distanceMeters) {
    if (!_isProximityActive) return;
    _updateProximityFeedback(distanceMeters);
  }

  void _updateProximityFeedback(double distanceMeters) {
    _proximityTimer?.cancel();

    // Calculate interval based on distance
    int intervalMs;
    if (distanceMeters > WorkoutConfig.proximityFar) {
      // No feedback when far
      return;
    } else if (distanceMeters > WorkoutConfig.proximityMedium) {
      // 15m-10m: Pulse every 2 seconds
      intervalMs = 2000;
    } else if (distanceMeters > WorkoutConfig.proximityClose) {
      // 10m-5m: Pulse every 1 second
      intervalMs = 1000;
    } else if (distanceMeters > WorkoutConfig.proximityCatch) {
      // 5m-2m: Pulse every 0.5 seconds
      intervalMs = 500;
    } else {
      // <2m: Continuous rapid pulses
      intervalMs = 200;
    }

    _proximityTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (_hasVibrator) {
        final intensity = _calculateIntensity(distanceMeters);
        Vibration.vibrate(
          duration: 50,
          amplitude: _hasAmplitudeControl ? intensity : -1,
        );
      }
    });
  }

  /// Calculate vibration intensity based on distance
  int _calculateIntensity(double distanceMeters) {
    if (distanceMeters > WorkoutConfig.proximityMedium) {
      return 100;
    } else if (distanceMeters > WorkoutConfig.proximityClose) {
      return 150;
    } else if (distanceMeters > WorkoutConfig.proximityCatch) {
      return 200;
    } else {
      return 255;
    }
  }

  /// Stop proximity feedback
  void stopProximityFeedback() {
    _proximityTimer?.cancel();
    _proximityTimer = null;
    _isProximityActive = false;
  }

  /// Cancel all vibrations
  Future<void> cancel() async {
    stopProximityFeedback();
    await Vibration.cancel();
  }

  /// Dispose resources
  void dispose() {
    cancel();
  }
}
