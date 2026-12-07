import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/emi_result.dart';
import '../controllers/emi_controller.dart';
import 'animated_amount.dart';
import 'donut_chart.dart';

/// Dark summary panel: monthly EMI, donut breakdown and totals.
class EmiResultPanel extends GetView<EmiController> {
  const EmiResultPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.panelStart, AppColors.panelEnd],
        ),
      ),
      child: Obx(() {
        final result = controller.result.value;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: result == null
              ? const _InvalidState(key: ValueKey('invalid'))
              : _ResultContent(
                  key: const ValueKey('result'),
                  result: result,
                  rate: controller.rate.value,
                ),
        );
      }),
    );
  }
}

class _ResultContent extends StatelessWidget {
  const _ResultContent({super.key, required this.result, required this.rate});

  final EmiResult result;
  final double rate;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final months = result.tenureMonths;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'MONTHLY EMI',
          style: text.labelMedium?.copyWith(
            color: AppColors.panelMuted,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AnimatedAmount(
            key: const Key('monthlyEmi'),
            value: result.monthlyEmi,
            style: text.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'for $months ${months == 1 ? 'month' : 'months'} at '
          '${AppFormatters.trimDecimal(rate)}% p.a.',
          style: text.bodyMedium?.copyWith(color: AppColors.panelMuted),
        ),
        const SizedBox(height: 28),
        Center(
          child: DonutChart(
            secondaryShare: result.interestShare,
            primaryColor: AppColors.principal,
            secondaryColor: AppColors.interest,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Interest',
                  style: text.labelSmall?.copyWith(color: AppColors.panelMuted),
                ),
                Text(
                  '${(result.interestShare * 100).toStringAsFixed(1)}%',
                  style: text.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        _StatRow(
          color: AppColors.principal,
          label: 'Principal amount',
          value: result.principal,
        ),
        const SizedBox(height: 14),
        _StatRow(
          key: const Key('totalInterest'),
          color: AppColors.interest,
          label: 'Total interest',
          value: result.totalInterest,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
        ),
        _StatRow(
          label: 'Total amount payable',
          value: result.totalPayment,
          emphasize: true,
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.emphasize = false,
  });

  final String label;
  final double value;
  final Color? color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        if (color != null) ...[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            label,
            style: text.bodyMedium?.copyWith(
              color: emphasize ? Colors.white : AppColors.panelMuted,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
        AnimatedAmount(
          value: value,
          style: (emphasize ? text.titleMedium : text.bodyLarge)?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InvalidState extends StatelessWidget {
  const _InvalidState({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: AppColors.accent,
              size: 32,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Check your inputs',
            style: text.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Fix the highlighted fields to see your monthly EMI and total interest.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.panelMuted),
          ),
        ],
      ),
    );
  }
}
