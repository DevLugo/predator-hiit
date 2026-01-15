/// Utility class for speed calculations
class SpeedCalculator {
  SpeedCalculator._();

  /// Convert meters per second to kilometers per hour
  static double msToKmh(double ms) => ms * 3.6;

  /// Convert kilometers per hour to meters per second
  static double kmhToMs(double kmh) => kmh / 3.6;

  /// Calculate distance traveled in meters
  static double calculateDistance(double speedMs, double timeSeconds) {
    return speedMs * timeSeconds;
  }

  /// Calculate time to cover distance at given speed
  static double calculateTime(double distanceMeters, double speedMs) {
    if (speedMs <= 0) return double.infinity;
    return distanceMeters / speedMs;
  }

  /// Calculate speed required to cover distance in time
  static double calculateSpeed(double distanceMeters, double timeSeconds) {
    if (timeSeconds <= 0) return 0;
    return distanceMeters / timeSeconds;
  }

  /// Calculate relative speed (user - rival)
  static double relativeSpeed(double userSpeedMs, double rivalSpeedMs) {
    return userSpeedMs - rivalSpeedMs;
  }

  /// Calculate time to catch rival
  static double? timeToCatch({
    required double gapMeters,
    required double userSpeedMs,
    required double rivalSpeedMs,
  }) {
    final relSpeed = relativeSpeed(userSpeedMs, rivalSpeedMs);
    if (relSpeed <= 0) return null; // Can't catch if not faster
    return gapMeters / relSpeed;
  }

  /// Check if user will catch rival within remaining time
  static bool willCatch({
    required double gapMeters,
    required double userSpeedMs,
    required double rivalSpeedMs,
    required double remainingSeconds,
  }) {
    final time = timeToCatch(
      gapMeters: gapMeters,
      userSpeedMs: userSpeedMs,
      rivalSpeedMs: rivalSpeedMs,
    );
    return time != null && time <= remainingSeconds;
  }

  /// Smooth speed value using exponential moving average
  static double smoothSpeed(double currentSmoothed, double newValue, {double alpha = 0.3}) {
    return alpha * newValue + (1 - alpha) * currentSmoothed;
  }

  /// Format speed for display
  static String formatSpeed(double kmh, {int decimals = 1}) {
    return kmh.toStringAsFixed(decimals);
  }

  /// Format distance for display
  static String formatDistance(double meters, {int decimals = 1}) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(decimals)} km';
    }
    return '${meters.toStringAsFixed(decimals)} m';
  }

  /// Calculate pace (minutes per kilometer)
  static double calculatePace(double speedKmh) {
    if (speedKmh <= 0) return 0;
    return 60 / speedKmh;
  }

  /// Format pace for display (mm:ss)
  static String formatPace(double paceMinPerKm) {
    final minutes = paceMinPerKm.floor();
    final seconds = ((paceMinPerKm - minutes) * 60).round();
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
