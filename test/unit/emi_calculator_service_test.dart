import 'package:emi_calculator/app/data/services/emi_calculator_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = EmiCalculatorService();

  group('EmiCalculatorService', () {
    test('computes standard EMI (₹10L, 10%, 20 yrs)', () {
      final r = service.calculate(
        principal: 1000000,
        annualRatePercent: 10,
        tenureMonths: 240,
      );
      expect(r.monthlyEmi, closeTo(9650.22, 0.01));
      expect(r.totalPayment, closeTo(9650.22 * 240, 1));
      expect(r.totalInterest, closeTo(r.totalPayment - 1000000, 0.001));
    });

    test('computes EMI for ₹5L, 8.5%, 5 yrs', () {
      final r = service.calculate(
        principal: 500000,
        annualRatePercent: 8.5,
        tenureMonths: 60,
      );
      expect(r.monthlyEmi, closeTo(10258.27, 0.01));
    });

    test('zero interest divides principal evenly', () {
      final r = service.calculate(
        principal: 120000,
        annualRatePercent: 0,
        tenureMonths: 12,
      );
      expect(r.monthlyEmi, 10000);
      expect(r.totalInterest, 0);
    });

    test('yearly schedule sums to principal and ends at zero balance', () {
      final r = service.calculate(
        principal: 750000,
        annualRatePercent: 9.25,
        tenureMonths: 43, // partial final year
      );
      expect(r.schedule.length, 4);
      final principalSum = r.schedule.fold<double>(
        0,
        (s, y) => s + y.principalPaid,
      );
      final interestSum = r.schedule.fold<double>(
        0,
        (s, y) => s + y.interestPaid,
      );
      expect(principalSum, closeTo(750000, 0.01));
      expect(interestSum, closeTo(r.totalInterest, 0.01));
      expect(r.schedule.last.closingBalance, 0);
    });
  });
}
