import 'dart:async';
import 'dart:collection';
import 'package:geolocator/geolocator.dart';
import '../core/constants/workout_config.dart';

/// GPS Service for tracking location and speed
class GpsService {
  static final GpsService _instance = GpsService._internal();
  factory GpsService() => _instance;
  GpsService._internal();

  StreamSubscription<Position>? _positionSubscription;
  final _speedController = StreamController<double>.broadcast();
  final _positionController = StreamController<Position>.broadcast();

  // Speed smoothing
  final Queue<double> _speedHistory = Queue();
  Position? _lastPosition;
  DateTime? _lastTimestamp;

  /// Stream of speed values in km/h
  Stream<double> get speedStream => _speedController.stream;

  /// Stream of position updates
  Stream<Position> get positionStream => _positionController.stream;

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check current permission status
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permissions
  Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  /// Check if we have required permissions
  Future<bool> hasPermissions() async {
    final permission = await checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Start tracking location and speed
  Future<void> startTracking() async {
    // Check permissions first
    if (!await hasPermissions()) {
      final permission = await requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        throw Exception('Location permission not granted');
      }
    }

    // Check if service is enabled
    if (!await isLocationServiceEnabled()) {
      throw Exception('Location services are disabled');
    }

    // Clear history
    _speedHistory.clear();
    _lastPosition = null;
    _lastTimestamp = null;

    // Configure location settings for high accuracy
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: WorkoutConfig.gpsDistanceFilter,
    );

    // Start listening to position updates
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(_onPositionUpdate);
  }

  /// Stop tracking
  Future<void> stopTracking() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _speedHistory.clear();
    _lastPosition = null;
    _lastTimestamp = null;
  }

  /// Handle position update
  void _onPositionUpdate(Position position) {
    // Emit position
    _positionController.add(position);

    // Calculate speed
    double speedKmh = 0;

    // Use GPS speed if available and accurate
    if (position.speed >= 0 && position.accuracy <= WorkoutConfig.maxGpsAccuracy) {
      speedKmh = position.speed * 3.6; // Convert m/s to km/h
    } else if (_lastPosition != null && _lastTimestamp != null) {
      // Calculate speed from distance and time
      final distance = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        position.latitude,
        position.longitude,
      );
      final timeDiff = position.timestamp.difference(_lastTimestamp!).inMilliseconds / 1000;

      if (timeDiff > 0) {
        speedKmh = (distance / timeDiff) * 3.6;
      }
    }

    // Filter out unrealistic speeds (> 50 km/h for running)
    if (speedKmh > 50) {
      speedKmh = _getSmoothedSpeed();
    }

    // Add to history for smoothing
    _speedHistory.add(speedKmh);
    if (_speedHistory.length > WorkoutConfig.speedSmoothingWindow) {
      _speedHistory.removeFirst();
    }

    // Emit smoothed speed
    _speedController.add(_getSmoothedSpeed());

    // Update last position
    _lastPosition = position;
    _lastTimestamp = position.timestamp;
  }

  /// Get smoothed speed from history
  double _getSmoothedSpeed() {
    if (_speedHistory.isEmpty) return 0;
    final sum = _speedHistory.reduce((a, b) => a + b);
    return sum / _speedHistory.length;
  }

  /// Get current position once
  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Calculate distance between two positions in meters
  double calculateDistance(Position start, Position end) {
    return Geolocator.distanceBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
  }

  /// Dispose resources
  void dispose() {
    _positionSubscription?.cancel();
    _speedController.close();
    _positionController.close();
  }
}
