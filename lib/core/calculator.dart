import 'dart:math' as math;

import '../models/vehicle.dart';

enum ChargeSource { home, public }

/// Result of a single trip estimate. All values in canonical units.
class TripEstimate {
  const TripEstimate({
    required this.distanceKm,
    required this.energyUsed,
    required this.batteryEnergyKwh,
    required this.totalCost,
    required this.people,
    required this.isElectric,
    required this.batteryPercent,
    required this.chargingStops,
    required this.unitPrice,
  });

  /// Total distance including the return leg if applicable.
  final double distanceKm;

  /// Litres (fuel) or kWh drawn from the charger (electric, incl. losses).
  final double energyUsed;

  /// kWh taken out of the battery while driving (electric only).
  final double batteryEnergyKwh;
  final double totalCost;
  final int people;
  final bool isElectric;

  /// Share of a full battery the trip needs (electric only, null if battery unknown).
  final double? batteryPercent;

  /// Rough number of charging stops for long trips (electric only).
  final int? chargingStops;

  /// Price per litre or per kWh used for this estimate.
  final double unitPrice;

  double get perPerson => people > 0 ? totalCost / people : totalCost;
  double get costPerKm => distanceKm > 0 ? totalCost / distanceKm : 0;
  bool get isValid => distanceKm > 0 && totalCost.isFinite && energyUsed > 0;
}

class TripCalculator {
  const TripCalculator._();

  /// Estimates a trip.
  ///
  /// [unitPrice] overrides the vehicle's stored price (per litre or per kWh).
  /// [chargingLossPercent] is the share of grid energy lost while charging.
  static TripEstimate estimate({
    required Vehicle vehicle,
    required double oneWayKm,
    bool roundTrip = false,
    int people = 1,
    double? unitPrice,
    ChargeSource source = ChargeSource.home,
    double chargingLossPercent = 10,
  }) {
    final km = math.max(0.0, oneWayKm) * (roundTrip ? 2 : 1);
    final ppl = math.max(1, people);

    if (!vehicle.isElectric) {
      final price = unitPrice ?? vehicle.pricePerL;
      final litres = vehicle.kmPerL > 0 ? km / vehicle.kmPerL : 0.0;
      return TripEstimate(
        distanceKm: km,
        energyUsed: litres,
        batteryEnergyKwh: 0,
        totalCost: litres * price,
        people: ppl,
        isElectric: false,
        batteryPercent: null,
        chargingStops: null,
        unitPrice: price,
      );
    }

    final price = unitPrice ??
        (source == ChargeSource.public && vehicle.hasPublicPrice
            ? vehicle.publicPricePerKwh
            : vehicle.homePricePerKwh);
    final batteryKwh = vehicle.kmPerKwh > 0 ? km / vehicle.kmPerKwh : 0.0;
    final loss = chargingLossPercent.clamp(0, 40) / 100;
    final gridKwh = batteryKwh / (1 - loss);

    double? pct;
    int? stops;
    if (vehicle.batteryKwh > 0) {
      pct = batteryKwh / vehicle.batteryKwh * 100;
      stops = chargingStopsFor(batteryKwh, vehicle.batteryKwh);
    }

    return TripEstimate(
      distanceKm: km,
      energyUsed: gridKwh,
      batteryEnergyKwh: batteryKwh,
      totalCost: gridKwh * price,
      people: ppl,
      isElectric: true,
      batteryPercent: pct,
      chargingStops: stops,
      unitPrice: price,
    );
  }

  /// Assumes the trip starts at 100%, keeps a 10% reserve, and each stop
  /// charges from 10% to 80% (the fast-charging sweet spot).
  static int chargingStopsFor(double neededKwh, double batteryKwh) {
    if (batteryKwh <= 0) return 0;
    final firstLeg = batteryKwh * 0.9;
    if (neededKwh <= firstLeg) return 0;
    final perStop = batteryKwh * 0.7;
    return ((neededKwh - firstLeg) / perStop).ceil();
  }

  /// Cost of driving [kmPerDay] on [daysPerWeek] days.
  static CommuteCost commute({
    required Vehicle vehicle,
    required double kmPerDay,
    required int daysPerWeek,
    double chargingLossPercent = 10,
  }) {
    final day = estimate(
      vehicle: vehicle,
      oneWayKm: kmPerDay,
      chargingLossPercent: chargingLossPercent,
    );
    return CommuteCost(day.totalCost, daysPerWeek.clamp(1, 7), day.energyUsed);
  }
}

class CommuteCost {
  const CommuteCost(this.perDay, this.daysPerWeek, this.energyPerDay);
  final double perDay;
  final int daysPerWeek;
  final double energyPerDay;

  static const double weeksPerMonth = 52 / 12;

  double get perWeek => perDay * daysPerWeek;
  double get perMonth => perWeek * weeksPerMonth;
  double get perYear => perWeek * 52;
  double get energyPerMonth => energyPerDay * daysPerWeek * weeksPerMonth;
}
