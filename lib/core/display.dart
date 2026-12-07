import '../models/settings.dart';
import '../models/vehicle.dart';
import 'calculator.dart';
import 'format.dart';

/// Formatting helpers that apply the user's chosen units.
extension SettingsDisplay on AppSettings {
  String distance(double km) => '${num1(distanceUnit.fromKm(km))} ${distanceUnit.short}';

  String fuelVolume(double litres) => '${num2(volumeUnit.fromLitres(litres))} ${volumeUnit.short}';

  String cost(double v) => money(currencySymbol, v);

  String costPerDistance(double perKm) {
    final perUnit = perKm * distanceUnit.toKm(1);
    return '${money(currencySymbol, perUnit)}/${distanceUnit.short}';
  }

  /// "Litres needed" or "kWh needed" value for an estimate.
  String energy(TripEstimate e) => e.isElectric ? '${num1(e.energyUsed)} kWh' : fuelVolume(e.energyUsed);

  String efficiency(Vehicle v) => v.isElectric
      ? '${num2(evEconomyUnit.fromKmPerKwh(v.kmPerKwh))} ${evEconomyUnit.short}'
      : '${num2(fuelEconomyUnit.fromKmPerL(v.kmPerL))} ${fuelEconomyUnit.short}';

  String unitPrice(Vehicle v) => v.isElectric
      ? '${money(currencySymbol, v.homePricePerKwh)}/kWh'
      : '${money(currencySymbol, volumeUnit.priceFromPerLitre(v.pricePerL))}/${volumeUnit.short}';

  /// The vehicle's stored price in display units (per volume unit or per kWh).
  double displayPrice(Vehicle v, ChargeSource source) {
    if (!v.isElectric) return volumeUnit.priceFromPerLitre(v.pricePerL);
    return source == ChargeSource.public && v.hasPublicPrice ? v.publicPricePerKwh : v.homePricePerKwh;
  }

  /// Converts a price typed in display units back to canonical.
  double canonicalPrice(Vehicle v, double displayValue) =>
      v.isElectric ? displayValue : volumeUnit.pricePerLitre(displayValue);

  String priceSuffix(Vehicle v) => v.isElectric ? 'per kWh' : 'per ${volumeUnit.short}';
}
