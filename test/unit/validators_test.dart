import 'package:emi_calculator/app/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('amount', () {
    test(
      'valid with grouping',
      () => expect(LoanValidators.amount('5,00,000'), isNull),
    );
    test(
      'empty',
      () => expect(LoanValidators.amount(''), 'Loan amount is required'),
    );
    test('below min', () => expect(LoanValidators.amount('9999'), isNotNull));
    test(
      'above max',
      () => expect(LoanValidators.amount('20000001'), isNotNull),
    );
  });

  group('rate', () {
    test('valid decimal', () => expect(LoanValidators.rate('8.75'), isNull));
    test(
      'empty',
      () => expect(LoanValidators.rate(' '), 'Interest rate is required'),
    );
    test(
      'too many decimals',
      () => expect(LoanValidators.rate('8.755'), isNotNull),
    );
    test('malformed', () => expect(LoanValidators.rate('8..5'), isNotNull));
    test('zero not allowed', () => expect(LoanValidators.rate('0'), isNotNull));
    test('above max', () => expect(LoanValidators.rate('31'), isNotNull));
  });

  group('tenure', () {
    test(
      'valid years',
      () => expect(LoanValidators.tenure('30', inYears: true), isNull),
    );
    test(
      'years above max',
      () => expect(LoanValidators.tenure('31', inYears: true), isNotNull),
    );
    test(
      'valid months',
      () => expect(LoanValidators.tenure('360', inYears: false), isNull),
    );
    test(
      'zero months',
      () => expect(LoanValidators.tenure('0', inYears: false), isNotNull),
    );
    test(
      'empty',
      () => expect(
        LoanValidators.tenure('', inYears: true),
        'Tenure is required',
      ),
    );
  });
}
