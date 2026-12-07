import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'emi_result_panel.dart';
import 'loan_inputs_panel.dart';

/// The self-contained, embeddable EMI calculator component.
///
/// Responsive: side-by-side on wide screens, stacked on narrow ones.
/// Requires an [EmiController] to be registered (see `EmiBinding`).
class EmiCalculatorCard extends StatelessWidget {
  const EmiCalculatorCard({super.key});

  static const double wideBreakpoint = 860;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E1B4B).withValues(alpha: 0.06),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= wideBreakpoint;
          final pad = constraints.maxWidth < 420 ? 20.0 : 32.0;

          if (wide) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: EdgeInsets.all(pad + 4),
                      child: const LoanInputsPanel(),
                    ),
                  ),
                  const Expanded(
                    flex: 5,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: EmiResultPanel(),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.all(pad),
                child: const LoanInputsPanel(),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(pad / 2, 0, pad / 2, pad / 2),
                child: const EmiResultPanel(),
              ),
            ],
          );
        },
      ),
    );
  }
}
