/// Business limits for the EMI calculator inputs.
///
/// Kept in one place so validation, sliders and tests stay in sync.
abstract final class LoanLimits {
  static const double minAmount = 10000;
  static const double maxAmount = 20000000; // ₹2 Cr
  static const double defaultAmount = 500000;

  static const double minRate = 0.1;
  static const double maxRate = 30;
  static const double defaultRate = 8.5;

  static const int minTenureMonths = 1;
  static const int maxTenureMonths = 360; // 30 years
  static const int defaultTenureMonths = 60;

  static const int minTenureYears = 1;
  static const int maxTenureYears = 30;
}
