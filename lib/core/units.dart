/// Unit definitions and conversions.
///
/// Internally the app always stores values in canonical units:
///   distance  -> kilometres
///   fuel      -> litres, efficiency in km per litre, price per litre
///   electric  -> kWh, efficiency in km per kWh, price per kWh
/// The user's chosen display units are converted at the UI boundary.
library;

const double kmPerMile = 1.609344;

enum DistanceUnit {
  km('km', 'Kilometres'),
  mi('mi', 'Miles');

  const DistanceUnit(this.short, this.label);
  final String short;
  final String label;

  double toKm(double v) => this == km ? v : v * kmPerMile;
  double fromKm(double v) => this == km ? v : v / kmPerMile;
}

enum VolumeUnit {
  litre('L', 'Litres', 1.0),
  usGallon('gal', 'US gallons', 3.785411784),
  ukGallon('gal', 'UK gallons', 4.54609);

  const VolumeUnit(this.short, this.label, this.litres);
  final String short;
  final String label;
  final double litres;

  double toLitres(double v) => v * litres;
  double fromLitres(double v) => v / litres;

  /// Price per this unit -> price per litre.
  double pricePerLitre(double pricePerUnit) => pricePerUnit / litres;

  /// Price per litre -> price per this unit.
  double priceFromPerLitre(double pricePerLitre) => pricePerLitre * litres;
}

enum FuelEconomyUnit {
  kmPerL('km/L', 'Kilometres per litre'),
  lPer100km('L/100 km', 'Litres per 100 km'),
  mpgUS('mpg (US)', 'Miles per US gallon'),
  mpgUK('mpg (UK)', 'Miles per UK gallon');

  const FuelEconomyUnit(this.short, this.label);
  final String short;
  final String label;

  /// Lower number = better (consumption rather than economy).
  bool get isConsumption => this == lPer100km;

  double toKmPerL(double v) {
    if (v <= 0) return 0;
    switch (this) {
      case kmPerL:
        return v;
      case lPer100km:
        return 100 / v;
      case mpgUS:
        return v * kmPerMile / VolumeUnit.usGallon.litres;
      case mpgUK:
        return v * kmPerMile / VolumeUnit.ukGallon.litres;
    }
  }

  double fromKmPerL(double k) {
    if (k <= 0) return 0;
    switch (this) {
      case kmPerL:
        return k;
      case lPer100km:
        return 100 / k;
      case mpgUS:
        return k * VolumeUnit.usGallon.litres / kmPerMile;
      case mpgUK:
        return k * VolumeUnit.ukGallon.litres / kmPerMile;
    }
  }
}

enum EvEconomyUnit {
  kmPerKwh('km/kWh', 'Kilometres per kWh'),
  kwhPer100km('kWh/100 km', 'kWh per 100 km'),
  whPerKm('Wh/km', 'Watt-hours per km'),
  miPerKwh('mi/kWh', 'Miles per kWh');

  const EvEconomyUnit(this.short, this.label);
  final String short;
  final String label;

  bool get isConsumption => this == kwhPer100km || this == whPerKm;

  double toKmPerKwh(double v) {
    if (v <= 0) return 0;
    switch (this) {
      case kmPerKwh:
        return v;
      case kwhPer100km:
        return 100 / v;
      case whPerKm:
        return 1000 / v;
      case miPerKwh:
        return v * kmPerMile;
    }
  }

  double fromKmPerKwh(double k) {
    if (k <= 0) return 0;
    switch (this) {
      case kmPerKwh:
        return k;
      case kwhPer100km:
        return 100 / k;
      case whPerKm:
        return 1000 / k;
      case miPerKwh:
        return k / kmPerMile;
    }
  }
}

T enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}
