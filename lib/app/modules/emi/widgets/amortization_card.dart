import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/emi_result.dart';
import '../controllers/emi_controller.dart';

/// Collapsible year-wise repayment schedule.
class AmortizationCard extends GetView<EmiController> {
  const AmortizationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final result = controller.result.value;
      if (result == null) return const SizedBox.shrink();

      final theme = Theme.of(context);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 6,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            title: Text(
              'Year-wise repayment schedule',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'See how each year splits between principal and interest',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            children: [_ScheduleTable(rows: result.schedule)],
          ),
        ),
      );
    });
  }
}

class _ScheduleTable extends StatelessWidget {
  const _ScheduleTable({required this.rows});

  final List<AmortizationYear> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final header = text.labelSmall?.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
    );
    final cell = text.bodySmall?.copyWith(
      fontWeight: FontWeight.w500,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget c(String v, TextStyle? s, {TextAlign align = TextAlign.right}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: align == TextAlign.left
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: Text(v, style: s, textAlign: align),
          ),
        );

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(0.7),
        1: FlexColumnWidth(1.2),
        2: FlexColumnWidth(1.2),
        3: FlexColumnWidth(1.3),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          children: [
            c('YEAR', header, align: TextAlign.left),
            c('PRINCIPAL', header),
            c('INTEREST', header),
            c('BALANCE', header),
          ],
        ),
        for (final (i, r) in rows.indexed)
          TableRow(
            decoration: BoxDecoration(
              color: i.isOdd ? const Color(0xFFF8FAFC) : null,
            ),
            children: [
              c('${r.year}', cell, align: TextAlign.left),
              c(
                AppFormatters.currency(r.principalPaid),
                cell?.copyWith(color: AppColors.primary),
              ),
              c(
                AppFormatters.currency(r.interestPaid),
                cell?.copyWith(color: const Color(0xFF0D9488)),
              ),
              c(AppFormatters.currency(r.closingBalance), cell),
            ],
          ),
      ],
    );
  }
}
