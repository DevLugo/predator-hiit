import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/workout_config.dart';

/// Storage Service for persisting user data and settings
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  // Keys
  static const String _keyPersonalBestSpeed = 'personal_best_speed';
  static const String _keyTotalWorkouts = 'total_workouts';
  static const String _keyTotalSprints = 'total_sprints';
  static const String _keyTotalRivalsCaught = 'total_rivals_caught';
  static const String _keyPreferredMode = 'preferred_mode';
  static const String _keySprintDuration = 'sprint_duration';
  static const String _keyRestDuration = 'rest_duration';
  static const String _keyTotalSprints2 = 'total_sprints_config';
  static const String _keyAudioEnabled = 'audio_enabled';
  static const String _keyHapticsEnabled = 'haptics_enabled';
  static const String _keyOnboardingComplete = 'onboarding_complete';

  /// Initialize the storage service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Ensure preferences are loaded
  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ============ Personal Best ============

  /// Get personal best speed in km/h
  Future<double> getPersonalBestSpeed() async {
    final prefs = await _getPrefs();
    return prefs.getDouble(_keyPersonalBestSpeed) ?? 28.5;
  }

  /// Set personal best speed
  Future<void> setPersonalBestSpeed(double speedKmh) async {
    final prefs = await _getPrefs();
    final currentBest = await getPersonalBestSpeed();
    if (speedKmh > currentBest) {
      await prefs.setDouble(_keyPersonalBestSpeed, speedKmh);
    }
  }

  // ============ Statistics ============

  /// Get total workouts completed
  Future<int> getTotalWorkouts() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_keyTotalWorkouts) ?? 0;
  }

  /// Increment total workouts
  Future<void> incrementTotalWorkouts() async {
    final prefs = await _getPrefs();
    final current = await getTotalWorkouts();
    await prefs.setInt(_keyTotalWorkouts, current + 1);
  }

  /// Get total sprints completed
  Future<int> getTotalSprintsCompleted() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_keyTotalSprints) ?? 0;
  }

  /// Add to total sprints
  Future<void> addTotalSprints(int count) async {
    final prefs = await _getPrefs();
    final current = await getTotalSprintsCompleted();
    await prefs.setInt(_keyTotalSprints, current + count);
  }

  /// Get total rivals caught
  Future<int> getTotalRivalsCaught() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_keyTotalRivalsCaught) ?? 0;
  }

  /// Add to total rivals caught
  Future<void> addTotalRivalsCaught(int count) async {
    final prefs = await _getPrefs();
    final current = await getTotalRivalsCaught();
    await prefs.setInt(_keyTotalRivalsCaught, current + count);
  }

  // ============ Settings ============

  /// Get preferred UI mode
  Future<UIMode> getPreferredMode() async {
    final prefs = await _getPrefs();
    final mode = prefs.getString(_keyPreferredMode);
    return mode == 'surge' ? UIMode.surge : UIMode.chase;
  }

  /// Set preferred UI mode
  Future<void> setPreferredMode(UIMode mode) async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyPreferredMode, mode == UIMode.surge ? 'surge' : 'chase');
  }

  /// Get sprint duration setting
  Future<int> getSprintDuration() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_keySprintDuration) ?? WorkoutConfig.defaultSprintDuration;
  }

  /// Set sprint duration
  Future<void> setSprintDuration(int seconds) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_keySprintDuration, seconds);
  }

  /// Get rest duration setting
  Future<int> getRestDuration() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_keyRestDuration) ?? WorkoutConfig.defaultRestDuration;
  }

  /// Set rest duration
  Future<void> setRestDuration(int seconds) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_keyRestDuration, seconds);
  }

  /// Get total sprints setting
  Future<int> getTotalSprintsSetting() async {
    final prefs = await _getPrefs();
    return prefs.getInt(_keyTotalSprints2) ?? WorkoutConfig.defaultTotalSprints;
  }

  /// Set total sprints
  Future<void> setTotalSprintsSetting(int count) async {
    final prefs = await _getPrefs();
    await prefs.setInt(_keyTotalSprints2, count);
  }

  /// Get audio enabled setting
  Future<bool> isAudioEnabled() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_keyAudioEnabled) ?? true;
  }

  /// Set audio enabled
  Future<void> setAudioEnabled(bool enabled) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_keyAudioEnabled, enabled);
  }

  /// Get haptics enabled setting
  Future<bool> isHapticsEnabled() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_keyHapticsEnabled) ?? true;
  }

  /// Set haptics enabled
  Future<void> setHapticsEnabled(bool enabled) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_keyHapticsEnabled, enabled);
  }

  /// Check if onboarding is complete
  Future<bool> isOnboardingComplete() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_keyOnboardingComplete) ?? false;
  }

  /// Set onboarding complete
  Future<void> setOnboardingComplete(bool complete) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_keyOnboardingComplete, complete);
  }

  // ============ Utilities ============

  /// Clear all data (for testing/reset)
  Future<void> clearAll() async {
    final prefs = await _getPrefs();
    await prefs.clear();
  }

  /// Save workout session summary
  Future<void> saveWorkoutSummary({
    required int sprintsCompleted,
    required int rivalsCaught,
    required double peakSpeed,
  }) async {
    await incrementTotalWorkouts();
    await addTotalSprints(sprintsCompleted);
    await addTotalRivalsCaught(rivalsCaught);
    await setPersonalBestSpeed(peakSpeed);
  }
}
