import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF9C94FF);
  static const Color primaryDark = Color(0xFF3D35CC);

  // Secondary
  static const Color secondary = Color(0xFF00D4FF);
  static const Color secondaryLight = Color(0xFF66E8FF);
  static const Color secondaryDark = Color(0xFF0099BB);

  // Accent
  static const Color accent = Color(0xFFFF6B9D);
  static const Color accentLight = Color(0xFFFF9DBE);
  static const Color accentDark = Color(0xFFCC3970);

  // Risk Colors
  static const Color riskLow = Color(0xFF00E676);
  static const Color riskModerate = Color(0xFFFFD740);
  static const Color riskHigh = Color(0xFFFF6D00);
  static const Color riskCritical = Color(0xFFFF1744);

  // Backgrounds
  static const Color backgroundDark = Color(0xFF0A0E27);
  static const Color backgroundDark2 = Color(0xFF0F1535);
  static const Color backgroundDark3 = Color(0xFF141A3C);
  static const Color backgroundLight = Color(0xFFF0F4FF);
  static const Color backgroundLight2 = Color(0xFFE8EEFF);
  static const Color surfaceDark = Color(0xFF1A2151);
  static const Color surfaceDark2 = Color(0xFF1E2761);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceLight2 = Color(0xFFF5F7FF);

  // Text
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB0B9E8);
  static const Color textPrimaryLight = Color(0xFF0A0E27);
  static const Color textSecondaryLight = Color(0xFF5A6070);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [backgroundDark, backgroundDark3],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [surfaceDark, surfaceDark2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient riskLowGradient = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00BFA5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient riskModerateGradient = LinearGradient(
    colors: [Color(0xFFFFD740), Color(0xFFFF8F00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient riskHighGradient = LinearGradient(
    colors: [Color(0xFFFF6D00), Color(0xFFDD2C00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient riskCriticalGradient = LinearGradient(
    colors: [Color(0xFFFF1744), Color(0xFFB71C1C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Glass
  static const Color glassLight = Color(0x1AFFFFFF);
  static const Color glassDark = Color(0x1A000000);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Shadows
  static const Color shadowPrimary = Color(0x556C63FF);
  static const Color shadowDark = Color(0x88000000);

  // Charts
  static const List<Color> chartColors = [
    primary,
    secondary,
    accent,
    riskLow,
    riskModerate,
    riskHigh,
    Color(0xFF7C4DFF),
    Color(0xFF00E5FF),
  ];
}
