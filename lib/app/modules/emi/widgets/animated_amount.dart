import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Counts smoothly between currency values whenever [value] changes.
class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({super.key, required this.value, this.style});

  final double value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        AppFormatters.currency(v),
        style: style,
        maxLines: 1,
        semanticsLabel: AppFormatters.currency(value),
      ),
    );
  }
}
