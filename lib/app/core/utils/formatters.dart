import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Display helpers using Indian number grouping (12,34,567).
abstract final class AppFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final NumberFormat _grouped = NumberFormat.decimalPattern('en_IN');
  static final _nonNumeric = RegExp(r'[^0-9.]');
  static final _trailingZeros = RegExp(r'\.?0+$');

  static String currency(num value) => _currency.format(value.round());

  static String grouped(num value) => _grouped.format(value.round());

  /// Short labels for slider bounds: ₹10K, ₹5L, ₹2Cr.
  static String compactCurrency(num value) {
    String trim(double v) =>
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    if (value >= 10000000) return '₹${trim(value / 10000000)}Cr';
    if (value >= 100000) return '₹${trim(value / 100000)}L';
    if (value >= 1000) return '₹${trim(value / 1000)}K';
    return '₹${value.toStringAsFixed(0)}';
  }

  /// Removes grouping characters so user input can be parsed.
  static double? parseNumber(String raw) {
    final cleaned = raw.replaceAll(_nonNumeric, '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// Trims trailing zeros: 8.50 -> 8.5, 12.0 -> 12.
  static String trimDecimal(double value, {int maxDigits = 2}) {
    final text = value.toStringAsFixed(maxDigits);
    return text.contains('.') ? text.replaceFirst(_trailingZeros, '') : text;
  }
}

/// Formats the amount field with Indian grouping while the user types.
class IndianAmountInputFormatter extends TextInputFormatter {
  static final _nonDigit = RegExp(r'[^0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_nonDigit, '');
    if (digits.isEmpty) return const TextEditingValue();

    // Cap length to avoid overflow from pasted garbage.
    final capped = digits.length > 12 ? digits.substring(0, 12) : digits;
    final formatted = AppFormatters.grouped(int.parse(capped));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
