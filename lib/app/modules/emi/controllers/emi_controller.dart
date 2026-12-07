import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/constants/loan_limits.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/emi_result.dart';
import '../../../data/services/emi_calculator_service.dart';

enum TenureUnit { years, months }

/// Owns all EMI calculator state. The view only reads observables and
/// forwards user events here; all maths lives in [EmiCalculatorService].
class EmiController extends GetxController {
  EmiController({required EmiCalculatorService service}) : _service = service;

  final EmiCalculatorService _service;

  final amountController = TextEditingController();
  final rateController = TextEditingController();
  final tenureController = TextEditingController();

  /// Last *valid* values — these drive the sliders and the calculation.
  final amount = LoanLimits.defaultAmount.obs;
  final rate = LoanLimits.defaultRate.obs;
  final tenureMonths = LoanLimits.defaultTenureMonths.obs;
  final tenureUnit = TenureUnit.years.obs;

  final amountError = RxnString();
  final rateError = RxnString();
  final tenureError = RxnString();

  /// `null` while any input is invalid.
  final result = Rxn<EmiResult>();

  /// Inputs behind the current [result]. Slider drags fire many times per
  /// second but snap to steps, so most ticks change nothing.
  ({double amount, double rate, int months})? _lastInputs;

  bool get isYears => tenureUnit.value == TenureUnit.years;

  bool get hasErrors =>
      amountError.value != null ||
      rateError.value != null ||
      tenureError.value != null;

  double get tenureSliderValue => isYears
      ? (tenureMonths.value / 12).roundToDouble()
      : tenureMonths.value.toDouble();
  double get tenureMin =>
      (isYears ? LoanLimits.minTenureYears : LoanLimits.minTenureMonths)
          .toDouble();
  double get tenureMax =>
      (isYears ? LoanLimits.maxTenureYears : LoanLimits.maxTenureMonths)
          .toDouble();

  @override
  void onInit() {
    super.onInit();
    _syncTextFields();
    _calculate();
  }

  @override
  void onClose() {
    amountController.dispose();
    rateController.dispose();
    tenureController.dispose();
    super.onClose();
  }

  // ---- Amount ---------------------------------------------------------------

  void onAmountChanged(String raw) {
    amountError.value = LoanValidators.amount(raw);
    if (amountError.value == null) {
      amount.value = AppFormatters.parseNumber(raw)!;
    }
    _calculate();
  }

  /// The amount slider uses a logarithmic scale (0–1) so both small and
  /// large loans are easy to pick on one track.
  static double amountToSlider(double amount) =>
      math.log(amount / LoanLimits.minAmount) /
      math.log(LoanLimits.maxAmount / LoanLimits.minAmount);

  static double sliderToAmount(double position) =>
      LoanLimits.minAmount *
      math.pow(LoanLimits.maxAmount / LoanLimits.minAmount, position);

  double get amountSliderPosition => amountToSlider(amount.value);

  void onAmountSlid(double position) {
    final value = sliderToAmount(position);
    final step = value >= 1000000
        ? 50000
        : value >= 100000
        ? 5000
        : 1000;
    amount.value = ((value / step).round() * step)
        .clamp(LoanLimits.minAmount, LoanLimits.maxAmount)
        .toDouble();
    amountError.value = null;
    _setText(amountController, AppFormatters.grouped(amount.value));
    _calculate();
  }

  // ---- Interest rate --------------------------------------------------------

  void onRateChanged(String raw) {
    rateError.value = LoanValidators.rate(raw);
    if (rateError.value == null) rate.value = double.parse(raw.trim());
    _calculate();
  }

  void onRateSlid(double value) {
    rate.value = (value * 20).round() / 20; // 0.05 steps
    rateError.value = null;
    _setText(rateController, AppFormatters.trimDecimal(rate.value));
    _calculate();
  }

  // ---- Tenure ---------------------------------------------------------------

  void onTenureChanged(String raw) {
    tenureError.value = LoanValidators.tenure(raw, inYears: isYears);
    if (tenureError.value == null) {
      final value = int.parse(raw.trim());
      tenureMonths.value = isYears ? value * 12 : value;
    }
    _calculate();
  }

  void onTenureSlid(double value) {
    final rounded = value.round();
    tenureMonths.value = isYears ? rounded * 12 : rounded;
    tenureError.value = null;
    _setText(tenureController, '$rounded');
    _calculate();
  }

  void setTenureUnit(TenureUnit unit) {
    if (unit == tenureUnit.value) return;
    tenureUnit.value = unit;
    if (unit == TenureUnit.years) {
      final years = (tenureMonths.value / 12).round().clamp(
        LoanLimits.minTenureYears,
        LoanLimits.maxTenureYears,
      );
      tenureMonths.value = years * 12;
    }
    tenureError.value = null;
    _setText(tenureController, _tenureDisplay);
    _calculate();
  }

  // ---- Misc -----------------------------------------------------------------

  void reset() {
    amount.value = LoanLimits.defaultAmount;
    rate.value = LoanLimits.defaultRate;
    tenureMonths.value = LoanLimits.defaultTenureMonths;
    tenureUnit.value = TenureUnit.years;
    amountError.value = null;
    rateError.value = null;
    tenureError.value = null;
    _syncTextFields();
    _calculate();
  }

  String get _tenureDisplay =>
      isYears ? '${tenureMonths.value ~/ 12}' : '${tenureMonths.value}';

  void _syncTextFields() {
    _setText(amountController, AppFormatters.grouped(amount.value));
    _setText(rateController, AppFormatters.trimDecimal(rate.value));
    _setText(tenureController, _tenureDisplay);
  }

  void _setText(TextEditingController controller, String text) {
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _calculate() {
    if (hasErrors) {
      result.value = null;
      return;
    }
    final inputs = (
      amount: amount.value,
      rate: rate.value,
      months: tenureMonths.value,
    );
    if (inputs == _lastInputs && result.value != null) return;
    _lastInputs = inputs;
    result.value = _service.calculate(
      principal: amount.value,
      annualRatePercent: rate.value,
      tenureMonths: tenureMonths.value,
    );
  }
}
