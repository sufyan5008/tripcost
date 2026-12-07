import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final NumberFormat _money = NumberFormat('#,##0.00');
final NumberFormat _num0 = NumberFormat('#,##0');
final NumberFormat _num1 = NumberFormat('#,##0.0');
final NumberFormat _num2 = NumberFormat('#,##0.##');

String money(String symbol, double v) {
  if (v.isNaN || v.isInfinite) return '$symbol —';
  return '$symbol ${_money.format(v)}';
}

String num0(double v) => _num0.format(v);
String num1(double v) => _num1.format(v);

/// Up to 2 decimals, trailing zeros dropped. Good for editable values.
String num2(double v) => _num2.format(v);

/// Plain number for pre-filling text fields (no grouping separators).
String editable(double v) {
  if (v == 0) return '';
  final s = v.toStringAsFixed(2);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Parses user input, accepting both "." and "," as decimal separator.
double parseNum(String s) {
  final cleaned = s.trim().replaceAll(',', '.');
  return double.tryParse(cleaned) ?? 0;
}

/// Allows digits and a single decimal separator.
final List<TextInputFormatter> decimalFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  TextInputFormatter.withFunction((oldValue, newValue) {
    final seps = RegExp(r'[.,]').allMatches(newValue.text).length;
    if (seps > 1 || newValue.text.length > 10) return oldValue;
    return newValue;
  }),
];

String shortDate(DateTime d) => DateFormat('d MMM yyyy').format(d);
String timeOfDay(DateTime d) => DateFormat('h:mm a').format(d);
