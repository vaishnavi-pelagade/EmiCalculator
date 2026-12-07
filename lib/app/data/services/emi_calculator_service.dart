import 'dart:math' as math;

import '../models/emi_result.dart';

/// Stateless EMI maths, isolated from UI/state so it can be unit tested.
///
/// EMI = P × r × (1 + r)^n / ((1 + r)^n − 1)
///   P = principal, r = monthly rate (annual / 12 / 100), n = months
class EmiCalculatorService {
  const EmiCalculatorService();

  EmiResult calculate({
    required double principal,
    required double annualRatePercent,
    required int tenureMonths,
  }) {
    assert(principal > 0 && tenureMonths > 0 && annualRatePercent >= 0);

    final r = annualRatePercent / 12 / 100;
    final n = tenureMonths;

    final double emi;
    if (r == 0) {
      emi = principal / n;
    } else {
      final factor = math.pow(1 + r, n).toDouble();
      emi = principal * r * factor / (factor - 1);
    }

    final totalPayment = emi * n;
    return EmiResult(
      principal: principal,
      annualRatePercent: annualRatePercent,
      monthlyEmi: emi,
      totalInterest: totalPayment - principal,
      totalPayment: totalPayment,
      tenureMonths: n,
      schedule: _buildYearlySchedule(principal, r, n, emi),
    );
  }

  List<AmortizationYear> _buildYearlySchedule(
    double principal,
    double r,
    int n,
    double emi,
  ) {
    final rows = <AmortizationYear>[];
    var balance = principal;
    var yearPrincipal = 0.0;
    var yearInterest = 0.0;

    for (var month = 1; month <= n; month++) {
      final interest = balance * r;
      var principalPart = emi - interest;
      if (month == n) principalPart = balance; // absorb rounding drift
      balance = math.max(0, balance - principalPart);
      yearPrincipal += principalPart;
      yearInterest += interest;

      if (month % 12 == 0 || month == n) {
        rows.add(
          AmortizationYear(
            year: (month / 12).ceil(),
            principalPaid: yearPrincipal,
            interestPaid: yearInterest,
            closingBalance: balance,
          ),
        );
        yearPrincipal = 0;
        yearInterest = 0;
      }
    }
    return rows;
  }
}
