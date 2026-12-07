import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/loan_limits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/emi_controller.dart';
import 'loan_input_field.dart';
import 'tenure_unit_toggle.dart';

class LoanInputsPanel extends GetView<EmiController> {
  const LoanInputsPanel({super.key});

  static final _amountFormatters = [IndianAmountInputFormatter()];
  static final _rateFormatters = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
    LengthLimitingTextInputFormatter(6),
  ];
  static final _tenureFormatters = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(3),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Loan details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              key: const Key('resetButton'),
              onPressed: controller.reset,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Adjust the values or type them in — results update instantly.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),

        // Loan amount
        Obx(
          () => LoanInputField(
            fieldKey: const Key('amountField'),
            label: 'Loan amount',
            icon: Icons.account_balance_wallet_outlined,
            controller: controller.amountController,
            onChanged: controller.onAmountChanged,
            errorText: controller.amountError.value,
            prefixText: '₹ ',
            inputFormatters: _amountFormatters,
            sliderValue: controller.amountSliderPosition,
            min: 0,
            max: 1,
            onSliderChanged: controller.onAmountSlid,
            minLabel: AppFormatters.compactCurrency(LoanLimits.minAmount),
            maxLabel: AppFormatters.compactCurrency(LoanLimits.maxAmount),
          ),
        ),
        const SizedBox(height: 28),

        // Interest rate
        Obx(
          () => LoanInputField(
            fieldKey: const Key('rateField'),
            label: 'Interest rate (p.a.)',
            icon: Icons.percent_rounded,
            controller: controller.rateController,
            onChanged: controller.onRateChanged,
            errorText: controller.rateError.value,
            suffixText: '%',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _rateFormatters,
            sliderValue: controller.rate.value,
            min: LoanLimits.minRate,
            max: LoanLimits.maxRate,
            onSliderChanged: controller.onRateSlid,
            minLabel: '${LoanLimits.minRate}%',
            maxLabel: '${LoanLimits.maxRate.toStringAsFixed(0)}%',
          ),
        ),
        const SizedBox(height: 28),

        // Tenure
        Obx(
          () => LoanInputField(
            fieldKey: const Key('tenureField'),
            label: 'Loan tenure',
            icon: Icons.calendar_month_outlined,
            controller: controller.tenureController,
            onChanged: controller.onTenureChanged,
            errorText: controller.tenureError.value,
            suffixText: controller.isYears ? 'years' : 'months',
            inputFormatters: _tenureFormatters,
            sliderValue: controller.tenureSliderValue,
            min: controller.tenureMin,
            max: controller.tenureMax,
            onSliderChanged: controller.onTenureSlid,
            minLabel: controller.isYears
                ? '${LoanLimits.minTenureYears} yr'
                : '${LoanLimits.minTenureMonths} mo',
            maxLabel: controller.isYears
                ? '${LoanLimits.maxTenureYears} yrs'
                : '${LoanLimits.maxTenureMonths} mo',
            trailing: TenureUnitToggle(
              value: controller.tenureUnit.value,
              onChanged: controller.setTenureUnit,
            ),
          ),
        ),
      ],
    );
  }
}
