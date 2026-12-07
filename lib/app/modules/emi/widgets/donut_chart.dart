import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated two-segment donut (principal vs interest).
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.secondaryShare,
    required this.primaryColor,
    required this.secondaryColor,
    this.size = 180,
    this.strokeWidth = 18,
    this.center,
  });

  /// Fraction (0–1) of the ring drawn in [secondaryColor].
  final double secondaryShare;
  final Color primaryColor;
  final Color secondaryColor;
  final double size;
  final double strokeWidth;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: secondaryShare.clamp(0, 1)),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, share, child) => CustomPaint(
        size: Size.square(size),
        painter: _DonutPainter(
          secondaryShare: share,
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
          strokeWidth: strokeWidth,
        ),
        child: child,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: center),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.secondaryShare,
    required this.primaryColor,
    required this.secondaryColor,
    required this.strokeWidth,
  });

  final double secondaryShare;
  final Color primaryColor;
  final Color secondaryColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - strokeWidth) / 2,
    );
    Paint arc(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const start = -math.pi / 2;
    const full = 2 * math.pi;
    // Small visual gap between segments, only when both are visible.
    final gap = (secondaryShare > 0.01 && secondaryShare < 0.99) ? 0.12 : 0.0;

    final secondarySweep = full * secondaryShare;
    final primarySweep = full - secondarySweep;

    if (primarySweep > gap) {
      canvas.drawArc(
        rect,
        start + gap / 2,
        primarySweep - gap,
        false,
        arc(primaryColor),
      );
    }
    if (secondarySweep > gap) {
      canvas.drawArc(
        rect,
        start + primarySweep + gap / 2,
        secondarySweep - gap,
        false,
        arc(secondaryColor),
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.secondaryShare != secondaryShare ||
      old.primaryColor != primaryColor ||
      old.secondaryColor != secondaryColor;
}
