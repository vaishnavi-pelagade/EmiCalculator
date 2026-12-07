/// One row of the year-wise amortization schedule.
class AmortizationYear {
  const AmortizationYear({
    required this.year,
    required this.principalPaid,
    required this.interestPaid,
    required this.closingBalance,
  });

  final int year;
  final double principalPaid;
  final double interestPaid;
  final double closingBalance;
}

/// Immutable output of an EMI calculation.
class EmiResult {
  const EmiResult({
    required this.principal,
    required this.annualRatePercent,
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
    required this.tenureMonths,
    required this.schedule,
  });

  final double principal;
  final double annualRatePercent;
  final double monthlyEmi;
  final double totalInterest;
  final double totalPayment;
  final int tenureMonths;
  final List<AmortizationYear> schedule;

  double get principalShare => totalPayment == 0 ? 0 : principal / totalPayment;
  double get interestShare =>
      totalPayment == 0 ? 0 : totalInterest / totalPayment;
}
