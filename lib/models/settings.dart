import 'package:flutter/material.dart';

import '../core/units.dart';

class AppSettings {
  const AppSettings({
    this.currencyCode = 'USD',
    this.currencySymbol = '\$',
    this.distanceUnit = DistanceUnit.km,
    this.volumeUnit = VolumeUnit.litre,
    this.fuelEconomyUnit = FuelEconomyUnit.kmPerL,
    this.evEconomyUnit = EvEconomyUnit.kmPerKwh,
    this.chargingLossPercent = 10,
    this.themeMode = ThemeMode.system,
  });

  final String currencyCode;
  final String currencySymbol;
  final DistanceUnit distanceUnit;
  final VolumeUnit volumeUnit;
  final FuelEconomyUnit fuelEconomyUnit;
  final EvEconomyUnit evEconomyUnit;

  /// Energy lost between the wall and the battery while charging.
  final double chargingLossPercent;
  final ThemeMode themeMode;

  /// Sensible defaults for the device's region.
  factory AppSettings.forRegion(String? countryCode, String currencyCode, String currencySymbol) {
    final cc = (countryCode ?? '').toUpperCase();
    const lPer100Regions = {
      'DE', 'FR', 'IT', 'ES', 'NL', 'BE', 'AT', 'CH', 'SE', 'NO', 'DK', 'FI', 'PL', 'PT', 'IE', 'CZ',
      'GR', 'HU', 'RO', 'SK', 'SI', 'HR', 'BG', 'LU', 'EE', 'LV', 'LT', 'AU', 'NZ', 'CA', 'CN', 'RU',
      'UA', 'TR', 'ZA', 'IL', 'SG', 'MY',
    };
    if (cc == 'US') {
      return AppSettings(
        currencyCode: currencyCode,
        currencySymbol: currencySymbol,
        distanceUnit: DistanceUnit.mi,
        volumeUnit: VolumeUnit.usGallon,
        fuelEconomyUnit: FuelEconomyUnit.mpgUS,
        evEconomyUnit: EvEconomyUnit.miPerKwh,
      );
    }
    if (cc == 'GB') {
      return AppSettings(
        currencyCode: currencyCode,
        currencySymbol: currencySymbol,
        distanceUnit: DistanceUnit.mi,
        volumeUnit: VolumeUnit.litre,
        fuelEconomyUnit: FuelEconomyUnit.mpgUK,
        evEconomyUnit: EvEconomyUnit.miPerKwh,
      );
    }
    if (lPer100Regions.contains(cc)) {
      return AppSettings(
        currencyCode: currencyCode,
        currencySymbol: currencySymbol,
        fuelEconomyUnit: FuelEconomyUnit.lPer100km,
        evEconomyUnit: EvEconomyUnit.kwhPer100km,
      );
    }
    return AppSettings(currencyCode: currencyCode, currencySymbol: currencySymbol);
  }

  AppSettings copyWith({
    String? currencyCode,
    String? currencySymbol,
    DistanceUnit? distanceUnit,
    VolumeUnit? volumeUnit,
    FuelEconomyUnit? fuelEconomyUnit,
    EvEconomyUnit? evEconomyUnit,
    double? chargingLossPercent,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      volumeUnit: volumeUnit ?? this.volumeUnit,
      fuelEconomyUnit: fuelEconomyUnit ?? this.fuelEconomyUnit,
      evEconomyUnit: evEconomyUnit ?? this.evEconomyUnit,
      chargingLossPercent: chargingLossPercent ?? this.chargingLossPercent,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'currencyCode': currencyCode,
        'currencySymbol': currencySymbol,
        'distanceUnit': distanceUnit.name,
        'volumeUnit': volumeUnit.name,
        'fuelEconomyUnit': fuelEconomyUnit.name,
        'evEconomyUnit': evEconomyUnit.name,
        'chargingLossPercent': chargingLossPercent,
        'themeMode': themeMode.name,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    return AppSettings(
      currencyCode: j['currencyCode'] as String? ?? 'USD',
      currencySymbol: j['currencySymbol'] as String? ?? '\$',
      distanceUnit: enumByName(DistanceUnit.values, j['distanceUnit'] as String?, DistanceUnit.km),
      volumeUnit: enumByName(VolumeUnit.values, j['volumeUnit'] as String?, VolumeUnit.litre),
      fuelEconomyUnit:
          enumByName(FuelEconomyUnit.values, j['fuelEconomyUnit'] as String?, FuelEconomyUnit.kmPerL),
      evEconomyUnit: enumByName(EvEconomyUnit.values, j['evEconomyUnit'] as String?, EvEconomyUnit.kmPerKwh),
      chargingLossPercent: (j['chargingLossPercent'] as num?)?.toDouble() ?? 10,
      themeMode: enumByName(ThemeMode.values, j['themeMode'] as String?, ThemeMode.system),
    );
  }
}
