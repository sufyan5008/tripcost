import 'package:intl/intl.dart';

class Currency {
  const Currency(this.code, this.symbol, this.name);
  final String code;
  final String symbol;
  final String name;
}

const List<Currency> kCurrencies = [
  Currency('USD', '\$', 'US Dollar'),
  Currency('EUR', '€', 'Euro'),
  Currency('GBP', '£', 'British Pound'),
  Currency('INR', '₹', 'Indian Rupee'),
  Currency('PKR', 'Rs', 'Pakistani Rupee'),
  Currency('BDT', '৳', 'Bangladeshi Taka'),
  Currency('LKR', 'Rs', 'Sri Lankan Rupee'),
  Currency('NPR', 'Rs', 'Nepalese Rupee'),
  Currency('AED', 'AED', 'UAE Dirham'),
  Currency('SAR', 'SAR', 'Saudi Riyal'),
  Currency('QAR', 'QAR', 'Qatari Riyal'),
  Currency('KWD', 'KWD', 'Kuwaiti Dinar'),
  Currency('OMR', 'OMR', 'Omani Rial'),
  Currency('TRY', '₺', 'Turkish Lira'),
  Currency('EGP', 'E£', 'Egyptian Pound'),
  Currency('NGN', '₦', 'Nigerian Naira'),
  Currency('KES', 'KSh', 'Kenyan Shilling'),
  Currency('ZAR', 'R', 'South African Rand'),
  Currency('CAD', 'CA\$', 'Canadian Dollar'),
  Currency('AUD', 'A\$', 'Australian Dollar'),
  Currency('NZD', 'NZ\$', 'New Zealand Dollar'),
  Currency('JPY', '¥', 'Japanese Yen'),
  Currency('CNY', 'CN¥', 'Chinese Yuan'),
  Currency('KRW', '₩', 'South Korean Won'),
  Currency('SGD', 'S\$', 'Singapore Dollar'),
  Currency('MYR', 'RM', 'Malaysian Ringgit'),
  Currency('IDR', 'Rp', 'Indonesian Rupiah'),
  Currency('PHP', '₱', 'Philippine Peso'),
  Currency('THB', '฿', 'Thai Baht'),
  Currency('VND', '₫', 'Vietnamese Dong'),
  Currency('BRL', 'R\$', 'Brazilian Real'),
  Currency('MXN', 'MX\$', 'Mexican Peso'),
  Currency('CHF', 'CHF', 'Swiss Franc'),
  Currency('SEK', 'kr', 'Swedish Krona'),
  Currency('NOK', 'kr', 'Norwegian Krone'),
  Currency('PLN', 'zł', 'Polish Zloty'),
];

/// Best-effort currency guess from the device locale (e.g. "en_PK").
Currency detectCurrency(String localeName) {
  try {
    final f = NumberFormat.simpleCurrency(locale: localeName);
    final code = f.currencyName;
    if (code != null) {
      for (final c in kCurrencies) {
        if (c.code == code) return c;
      }
      return Currency(code, f.currencySymbol, code);
    }
  } catch (_) {
    // Unknown locale: fall through to default.
  }
  return kCurrencies.first;
}
