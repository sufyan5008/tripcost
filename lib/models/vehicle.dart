import 'package:flutter/material.dart';

import '../core/units.dart';

enum EnergyType {
  fuel('Fuel', Icons.local_gas_station_rounded),
  electric('Electric', Icons.bolt_rounded);

  const EnergyType(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum FuelKind {
  petrol('Petrol / Gasoline'),
  diesel('Diesel'),
  lpg('LPG / Autogas'),
  other('Other');

  const FuelKind(this.label);
  final String label;
}

enum VehicleBody {
  car('Car', Icons.directions_car_filled_rounded),
  suv('SUV / Jeep', Icons.airport_shuttle_rounded),
  motorcycle('Motorcycle', Icons.two_wheeler_rounded),
  scooter('Scooter', Icons.electric_scooter_rounded),
  rickshaw('Rickshaw / Tuk-tuk', Icons.electric_rickshaw_rounded),
  van('Van / Pickup', Icons.local_shipping_rounded),
  other('Other', Icons.commute_rounded);

  const VehicleBody(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A saved vehicle. All numbers are stored in canonical units
/// (km per litre, price per litre, km per kWh, price per kWh).
class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.energy,
    required this.body,
    this.fuelKind = FuelKind.petrol,
    this.kmPerL = 0,
    this.pricePerL = 0,
    this.kmPerKwh = 0,
    this.batteryKwh = 0,
    this.homePricePerKwh = 0,
    this.publicPricePerKwh = 0,
  });

  final String id;
  final String name;
  final EnergyType energy;
  final VehicleBody body;

  // Fuel
  final FuelKind fuelKind;
  final double kmPerL;
  final double pricePerL;

  // Electric
  final double kmPerKwh;
  final double batteryKwh;
  final double homePricePerKwh;
  final double publicPricePerKwh;

  bool get isElectric => energy == EnergyType.electric;
  bool get hasPublicPrice => publicPricePerKwh > 0;

  /// Estimated full-battery range in km (0 if unknown).
  double get rangeKm => isElectric ? batteryKwh * kmPerKwh : 0;

  String get subtitle => isElectric ? 'Electric · ${body.label}' : '${fuelKind.label.split(' ').first} · ${body.label}';

  Vehicle copyWith({
    String? name,
    EnergyType? energy,
    VehicleBody? body,
    FuelKind? fuelKind,
    double? kmPerL,
    double? pricePerL,
    double? kmPerKwh,
    double? batteryKwh,
    double? homePricePerKwh,
    double? publicPricePerKwh,
  }) {
    return Vehicle(
      id: id,
      name: name ?? this.name,
      energy: energy ?? this.energy,
      body: body ?? this.body,
      fuelKind: fuelKind ?? this.fuelKind,
      kmPerL: kmPerL ?? this.kmPerL,
      pricePerL: pricePerL ?? this.pricePerL,
      kmPerKwh: kmPerKwh ?? this.kmPerKwh,
      batteryKwh: batteryKwh ?? this.batteryKwh,
      homePricePerKwh: homePricePerKwh ?? this.homePricePerKwh,
      publicPricePerKwh: publicPricePerKwh ?? this.publicPricePerKwh,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'energy': energy.name,
        'body': body.name,
        'fuelKind': fuelKind.name,
        'kmPerL': kmPerL,
        'pricePerL': pricePerL,
        'kmPerKwh': kmPerKwh,
        'batteryKwh': batteryKwh,
        'homePricePerKwh': homePricePerKwh,
        'publicPricePerKwh': publicPricePerKwh,
      };

  factory Vehicle.fromJson(Map<String, dynamic> j) {
    double d(String k) => (j[k] as num?)?.toDouble() ?? 0;
    return Vehicle(
      id: j['id'] as String,
      name: j['name'] as String? ?? 'Vehicle',
      energy: enumByName(EnergyType.values, j['energy'] as String?, EnergyType.fuel),
      body: enumByName(VehicleBody.values, j['body'] as String?, VehicleBody.car),
      fuelKind: enumByName(FuelKind.values, j['fuelKind'] as String?, FuelKind.petrol),
      kmPerL: d('kmPerL'),
      pricePerL: d('pricePerL'),
      kmPerKwh: d('kmPerKwh'),
      batteryKwh: d('batteryKwh'),
      homePricePerKwh: d('homePricePerKwh'),
      publicPricePerKwh: d('publicPricePerKwh'),
    );
  }
}
