import '../../features/workout/models/rival.dart';

/// Default rivals configuration
class RivalsConfig {
  RivalsConfig._();

  /// Amateur - Entry level
  static const Rival amateur = Rival(
    id: 'amateur',
    name: 'AMATEUR',
    shortName: 'AMA',
    speedMs: 6.5,
    speedKmh: 23.4,
    priority: 1,
  );

  /// Personal Best - User's record
  static Rival personalBest({double? speedKmh}) => Rival(
        id: 'personal_best',
        name: 'TU MEJOR',
        shortName: 'TUM',
        speedMs: (speedKmh ?? 28.5) / 3.6,
        speedKmh: speedKmh ?? 28.5,
        priority: 2,
      );

  /// Pro - Professional level
  static const Rival pro = Rival(
    id: 'pro',
    name: 'PRO',
    shortName: 'PRO',
    speedMs: 8.89,
    speedKmh: 32.0,
    priority: 3,
  );

  /// Elite - Mbappé level
  static const Rival elite = Rival(
    id: 'elite',
    name: 'MBAPPE',
    shortName: 'MBA',
    speedMs: 10.0,
    speedKmh: 36.0,
    priority: 4,
  );

  /// Get all default rivals
  static List<Rival> getDefaultRivals({double? personalBestSpeed}) => [
        amateur,
        personalBest(speedKmh: personalBestSpeed),
        pro,
        elite,
      ];

  /// Get rival by ID
  static Rival? getRivalById(String id, {double? personalBestSpeed}) {
    switch (id) {
      case 'amateur':
        return amateur;
      case 'personal_best':
        return personalBest(speedKmh: personalBestSpeed);
      case 'pro':
        return pro;
      case 'elite':
        return elite;
      default:
        return null;
    }
  }
}
