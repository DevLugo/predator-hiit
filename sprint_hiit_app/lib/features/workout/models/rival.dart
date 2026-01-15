import 'package:flutter/foundation.dart';

/// Represents a virtual rival that the user races against
@immutable
class Rival {
  final String id;
  final String name;
  final String shortName;
  final double speedMs; // Meters per second
  final double speedKmh; // Kilometers per hour
  final int priority; // 1-4 (difficulty order)
  final double currentDistance; // Current distance in race
  final bool isCaught; // If user caught this rival

  const Rival({
    required this.id,
    required this.name,
    required this.shortName,
    required this.speedMs,
    required this.speedKmh,
    required this.priority,
    this.currentDistance = 0,
    this.isCaught = false,
  });

  /// Create a copy with updated values
  Rival copyWith({
    String? id,
    String? name,
    String? shortName,
    double? speedMs,
    double? speedKmh,
    int? priority,
    double? currentDistance,
    bool? isCaught,
  }) {
    return Rival(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      speedMs: speedMs ?? this.speedMs,
      speedKmh: speedKmh ?? this.speedKmh,
      priority: priority ?? this.priority,
      currentDistance: currentDistance ?? this.currentDistance,
      isCaught: isCaught ?? this.isCaught,
    );
  }

  /// Update rival position after time delta
  Rival updatePosition(double deltaSeconds) {
    return copyWith(
      currentDistance: currentDistance + (speedMs * deltaSeconds),
    );
  }

  /// Check if this rival was caught by the user
  Rival checkCaught(double userDistance) {
    if (isCaught) return this;
    return copyWith(isCaught: userDistance >= currentDistance);
  }

  /// Calculate distance gap from user
  double getGapFrom(double userDistance) {
    return currentDistance - userDistance;
  }

  /// Initialize with head start based on priority
  Rival initializeWithHeadStart(double headStartPerLevel) {
    return copyWith(
      currentDistance: headStartPerLevel * priority,
      isCaught: false,
    );
  }

  /// Reset rival for new sprint
  Rival reset() {
    return copyWith(
      currentDistance: 0,
      isCaught: false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Rival &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          currentDistance == other.currentDistance &&
          isCaught == other.isCaught;

  @override
  int get hashCode => Object.hash(id, currentDistance, isCaught);

  @override
  String toString() {
    return 'Rival{id: $id, name: $name, speedKmh: $speedKmh, distance: ${currentDistance.toStringAsFixed(1)}m, caught: $isCaught}';
  }
}
