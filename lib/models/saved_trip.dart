import '../core/units.dart';
import 'vehicle.dart';

/// A trip estimate the user chose to keep. Values are frozen at save time,
/// including the currency symbol, so history stays accurate if settings change.
class SavedTrip {
  const SavedTrip({
    required this.id,
    required this.createdAt,
    required this.title,
    required this.vehicleName,
    required this.energy,
    required this.distanceKm,
    required this.roundTrip,
    required this.people,
    required this.totalCost,
    required this.energyUsed,
    required this.currencySymbol,
  });

  final String id;
  final DateTime createdAt;
  final String title;
  final String vehicleName;
  final EnergyType energy;

  /// Total distance driven (already doubled for round trips).
  final double distanceKm;
  final bool roundTrip;
  final int people;
  final double totalCost;

  /// Litres for fuel vehicles, kWh (from the grid) for electric.
  final double energyUsed;
  final String currencySymbol;

  double get perPerson => people > 0 ? totalCost / people : totalCost;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'title': title,
        'vehicleName': vehicleName,
        'energy': energy.name,
        'distanceKm': distanceKm,
        'roundTrip': roundTrip,
        'people': people,
        'totalCost': totalCost,
        'energyUsed': energyUsed,
        'currencySymbol': currencySymbol,
      };

  factory SavedTrip.fromJson(Map<String, dynamic> j) {
    return SavedTrip(
      id: j['id'] as String,
      createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      title: j['title'] as String? ?? '',
      vehicleName: j['vehicleName'] as String? ?? '',
      energy: enumByName(EnergyType.values, j['energy'] as String?, EnergyType.fuel),
      distanceKm: (j['distanceKm'] as num?)?.toDouble() ?? 0,
      roundTrip: j['roundTrip'] as bool? ?? false,
      people: (j['people'] as num?)?.toInt() ?? 1,
      totalCost: (j['totalCost'] as num?)?.toDouble() ?? 0,
      energyUsed: (j['energyUsed'] as num?)?.toDouble() ?? 0,
      currencySymbol: j['currencySymbol'] as String? ?? '',
    );
  }
}
