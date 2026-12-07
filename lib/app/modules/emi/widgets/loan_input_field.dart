import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';

/// A labelled text input paired with a slider, used for every loan parameter.
/// Stateless: it renders whatever the controller hands it.
class LoanInputField extends StatelessWidget {
  const LoanInputField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    required this.onChanged,
    required this.sliderValue,
    required this.min,
    required this.max,
    required this.onSliderChanged,
    required this.minLabel,
    required this.maxLabel,
    this.errorText,
    this.prefixText,
    this.suffixText,
    this.inputFormatters,
    this.keyboardType = TextInputType.number,
    this.divisions,
    this.trailing,
    this.fieldKey,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final double sliderValue;
  final double min;
  final double max;
  final ValueChanged<double> onSliderChanged;
  final String minLabel;
  final String maxLabel;
  final String? errorText;
  final String? prefixText;
  final String? suffixText;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType keyboardType;
  final int? divisions;
  final Widget? trailing;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final affixStyle = theme.textTheme.titleMedium?.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: fieldKey,
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            prefixText: prefixText,
            prefixStyle: affixStyle,
            suffixText: suffixText,
            suffixStyle: affixStyle,
            errorText: errorText,
            errorMaxLines: 2,
          ),
        ),
        const SizedBox(height: 6),
        Slider(
          value: sliderValue.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onSliderChanged,
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(minLabel, style: _boundStyle(theme)),
            Text(maxLabel, style: _boundStyle(theme)),
          ],
        ),
      ],
    );
  }

  TextStyle? _boundStyle(ThemeData theme) => theme.textTheme.labelSmall
      ?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500);
}
