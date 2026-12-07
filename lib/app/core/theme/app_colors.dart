import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color accent = Color(0xFF2DD4BF);

  static const Color background = Color(0xFFF4F6FB);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF8FAFC); // input fill, zebra rows
  static const Color toggleTrack = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE4E7EF);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color error = Color(0xFFDC2626);

  static const Color panelStart = Color(0xFF0F172A);
  static const Color panelEnd = Color(0xFF1E1B4B);
  static const Color panelMuted = Color(0xFF94A3B8);

  /// Donut / legend colours (on the dark result panel).
  static const Color principal = primaryLight;
  static const Color interest = accent;

  /// The same series on light surfaces (darker for contrast).
  static const Color principalOnLight = primary;
  static const Color interestOnLight = Color(0xFF0D9488);
}
