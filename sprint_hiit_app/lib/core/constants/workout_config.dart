/// Workout configuration constants
class WorkoutConfig {
  WorkoutConfig._();

  /// Default sprint duration in seconds
  static const int defaultSprintDuration = 30;

  /// Default rest duration in seconds
  static const int defaultRestDuration = 45;

  /// Default number of sprints
  static const int defaultTotalSprints = 6;

  /// Head start distance for rivals (meters per priority level)
  static const double headStartMeters = 3.0;

  /// Countdown duration before sprint starts
  static const int countdownDuration = 3;

  /// GPS update interval in milliseconds
  static const int gpsUpdateInterval = 500;

  /// Distance filter for GPS updates (meters)
  static const int gpsDistanceFilter = 1;

  /// Maximum GPS accuracy accepted (meters)
  static const double maxGpsAccuracy = 10.0;

  /// Speed smoothing - number of readings to average
  static const int speedSmoothingWindow = 3;

  /// Proximity thresholds for haptics (meters)
  static const double proximityFar = 15.0;
  static const double proximityMedium = 10.0;
  static const double proximityClose = 5.0;
  static const double proximityCatch = 2.0;

  /// Audio feedback intervals
  static const int speedUpdateInterval = 10; // seconds
  static const int warningTimeThreshold = 10; // seconds
  static const int criticalTimeThreshold = 5; // seconds

  /// Animation durations
  static const Duration pageDuration = Duration(milliseconds: 300);
  static const Duration fadeInDuration = Duration(milliseconds: 600);
  static const Duration catchPulseDuration = Duration(milliseconds: 400);
  static const Duration glowDuration = Duration(milliseconds: 2000);
  static const Duration countdownAnimDuration = Duration(milliseconds: 1000);
}

/// UI Mode enum
enum UIMode {
  chase,
  surge,
}

/// Workout phase enum
enum WorkoutPhase {
  ready,
  sprint,
  rest,
  complete,
}
