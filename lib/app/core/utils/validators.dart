import '../constants/loan_limits.dart';
import 'formatters.dart';

/// Pure validation functions. Each returns `null` when the input is valid,
/// or a user-facing error message otherwise.
abstract final class LoanValidators {
  static final _rateFormat = RegExp(r'^\d*\.?\d{0,2}$');

  static String? amount(String raw) {
    if (raw.trim().isEmpty) return 'Loan amount is required';
    final value = AppFormatters.parseNumber(raw);
    if (value == null) return 'Enter a valid number';
    if (value < LoanLimits.minAmount || value > LoanLimits.maxAmount) {
      return 'Enter between ${AppFormatters.currency(LoanLimits.minAmount)} '
          'and ${AppFormatters.currency(LoanLimits.maxAmount)}';
    }
    return null;
  }

  static String? rate(String raw) {
    if (raw.trim().isEmpty) return 'Interest rate is required';
    if (!_rateFormat.hasMatch(raw.trim())) {
      return 'Use up to 2 decimal places';
    }
    final value = double.tryParse(raw.trim());
    if (value == null) return 'Enter a valid number';
    if (value < LoanLimits.minRate || value > LoanLimits.maxRate) {
      return 'Enter between ${LoanLimits.minRate}% and '
          '${LoanLimits.maxRate.toStringAsFixed(0)}%';
    }
    return null;
  }

  static String? tenure(String raw, {required bool inYears}) {
    if (raw.trim().isEmpty) return 'Tenure is required';
    final value = int.tryParse(raw.trim());
    if (value == null) return 'Enter whole ${inYears ? 'years' : 'months'}';

    final min = inYears
        ? LoanLimits.minTenureYears
        : LoanLimits.minTenureMonths;
    final max = inYears
        ? LoanLimits.maxTenureYears
        : LoanLimits.maxTenureMonths;
    if (value < min || value > max) {
      return 'Enter between $min and $max ${inYears ? 'years' : 'months'}';
    }
    return null;
  }
}
