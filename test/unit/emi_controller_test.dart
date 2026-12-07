import 'package:emi_calculator/app/data/services/emi_calculator_service.dart';
import 'package:emi_calculator/app/modules/emi/controllers/emi_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  late EmiController c;

  setUp(() {
    Get.testMode = true;
    c = Get.put(EmiController(service: const EmiCalculatorService()));
  });

  tearDown(Get.reset);

  test('calculates on init with defaults', () {
    expect(c.result.value, isNotNull);
    expect(c.result.value!.monthlyEmi, closeTo(10258.27, 0.01));
    expect(c.tenureController.text, '5');
  });

  test('invalid input clears result, fixing it restores result', () {
    c.onRateChanged('45');
    expect(c.rateError.value, isNotNull);
    expect(c.result.value, isNull);

    c.onRateChanged('10');
    expect(c.rateError.value, isNull);
    expect(c.result.value, isNotNull);
  });

  test('switching tenure unit converts the value', () {
    c.setTenureUnit(TenureUnit.months);
    expect(c.tenureController.text, '60');
    expect(c.tenureMonths.value, 60);

    c.onTenureChanged('18');
    c.setTenureUnit(TenureUnit.years);
    expect(c.tenureController.text, '2'); // 18 months rounds to 2 years
    expect(c.tenureMonths.value, 24);
  });

  test('slider updates text field and clears errors', () {
    c.onAmountChanged('1');
    expect(c.amountError.value, isNotNull);

    c.onAmountSlid(EmiController.amountToSlider(1234567));
    expect(c.amountError.value, isNull);
    expect(c.amount.value, 1250000);
    expect(c.amountController.text, '12,50,000');
  });

  test('reset restores defaults', () {
    c.onAmountChanged('');
    c.setTenureUnit(TenureUnit.months);
    c.reset();
    expect(c.amountError.value, isNull);
    expect(c.tenureUnit.value, TenureUnit.years);
    expect(c.amountController.text, '5,00,000');
  });

  test('slider ticks that snap to the same value do not recalculate', () {
    c.onAmountSlid(EmiController.amountToSlider(1234567));
    final first = c.result.value;
    c.onAmountSlid(EmiController.amountToSlider(1240000)); // also 12,50,000
    expect(c.result.value, same(first));

    c.onAmountSlid(EmiController.amountToSlider(1500000));
    expect(c.result.value, isNot(same(first)));
  });

  test('result carries the rate it was computed with', () {
    c.onRateChanged('9.25');
    expect(c.result.value!.annualRatePercent, 9.25);
  });
}
