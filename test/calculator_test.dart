import 'package:flutter_test/flutter_test.dart';
import 'package:tripcost/core/calculator.dart';
import 'package:tripcost/core/format.dart';
import 'package:tripcost/core/units.dart';
import 'package:tripcost/models/vehicle.dart';

void main() {
  const car = Vehicle(
    id: 'c',
    name: 'Car',
    energy: EnergyType.fuel,
    body: VehicleBody.car,
    kmPerL: 15,
    pricePerL: 2,
  );
  const ev = Vehicle(
    id: 'e',
    name: 'EV',
    energy: EnergyType.electric,
    body: VehicleBody.car,
    kmPerKwh: 6,
    batteryKwh: 60,
    homePricePerKwh: 0.2,
    publicPricePerKwh: 0.5,
  );

  group('fuel', () {
    test('basic trip', () {
      final e = TripCalculator.estimate(vehicle: car, oneWayKm: 150);
      expect(e.energyUsed, closeTo(10, 1e-9));
      expect(e.totalCost, closeTo(20, 1e-9));
      expect(e.costPerKm, closeTo(20 / 150, 1e-9));
    });

    test('round trip and split', () {
      final e = TripCalculator.estimate(vehicle: car, oneWayKm: 150, roundTrip: true, people: 4);
      expect(e.distanceKm, 300);
      expect(e.totalCost, closeTo(40, 1e-9));
      expect(e.perPerson, closeTo(10, 1e-9));
    });

    test('price override', () {
      final e = TripCalculator.estimate(vehicle: car, oneWayKm: 150, unitPrice: 3);
      expect(e.totalCost, closeTo(30, 1e-9));
    });

    test('zero distance is invalid', () {
      expect(TripCalculator.estimate(vehicle: car, oneWayKm: 0).isValid, isFalse);
    });
  });

  group('electric', () {
    test('includes charging loss', () {
      final e = TripCalculator.estimate(vehicle: ev, oneWayKm: 120, chargingLossPercent: 10);
      expect(e.batteryEnergyKwh, closeTo(20, 1e-9));
      expect(e.energyUsed, closeTo(20 / 0.9, 1e-9));
      expect(e.totalCost, closeTo(20 / 0.9 * 0.2, 1e-9));
      expect(e.batteryPercent, closeTo(20 / 60 * 100, 1e-9));
      expect(e.chargingStops, 0);
    });

    test('public charging price', () {
      final e = TripCalculator.estimate(vehicle: ev, oneWayKm: 120, source: ChargeSource.public, chargingLossPercent: 0);
      expect(e.totalCost, closeTo(20 * 0.5, 1e-9));
    });

    test('charging stops on long trips', () {
      // 60 kWh battery: first leg 54 kWh, each stop adds 42 kWh.
      expect(TripCalculator.chargingStopsFor(54, 60), 0);
      expect(TripCalculator.chargingStopsFor(55, 60), 1);
      expect(TripCalculator.chargingStopsFor(96, 60), 1);
      expect(TripCalculator.chargingStopsFor(97, 60), 2);
    });
  });

  test('commute budget', () {
    final c = TripCalculator.commute(vehicle: car, kmPerDay: 30, daysPerWeek: 5);
    expect(c.perDay, closeTo(4, 1e-9));
    expect(c.perWeek, closeTo(20, 1e-9));
    expect(c.perYear, closeTo(1040, 1e-9));
    expect(c.perMonth, closeTo(1040 / 12, 1e-9));
  });

  group('units', () {
    test('fuel economy round-trips', () {
      for (final u in FuelEconomyUnit.values) {
        expect(u.toKmPerL(u.fromKmPerL(15)), closeTo(15, 1e-9), reason: u.name);
      }
      expect(FuelEconomyUnit.lPer100km.fromKmPerL(20), closeTo(5, 1e-9));
      expect(FuelEconomyUnit.mpgUS.toKmPerL(30), closeTo(12.754, 1e-3));
    });

    test('EV economy round-trips', () {
      for (final u in EvEconomyUnit.values) {
        expect(u.toKmPerKwh(u.fromKmPerKwh(6)), closeTo(6, 1e-9), reason: u.name);
      }
      expect(EvEconomyUnit.whPerKm.fromKmPerKwh(5), closeTo(200, 1e-9));
    });

    test('volume price conversion', () {
      expect(VolumeUnit.usGallon.pricePerLitre(3.785411784), closeTo(1, 1e-9));
      expect(VolumeUnit.litre.priceFromPerLitre(1.5), 1.5);
    });

    test('miles', () {
      expect(DistanceUnit.mi.toKm(10), closeTo(16.09344, 1e-9));
    });
  });

  test('parseNum accepts comma decimals', () {
    expect(parseNum('12,5'), 12.5);
    expect(parseNum(' 7.25 '), 7.25);
    expect(parseNum('abc'), 0);
    expect(editable(12.50), '12.5');
    expect(editable(3), '3');
  });
}
