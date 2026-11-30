import 'package:flutter/material.dart';

/// Design tokens and theme constants for the StepTracker UI.
class StepTrackerColors {
  // Background gradient colors
  static const Color backgroundLightTop = Color(0xFFF4FAFD);
  static const Color backgroundLightBottom = Color(0xFFFFFFFF);

  // Dark Mode Background & Surface
  static const Color darkBackgroundTop = Color(0xFF09120E);
  static const Color darkBackgroundBottom = Color(0xFF050A08);
  static const Color darkCardSurface = Color(0xFF111A15);
  static const Color darkCardBorder = Color(0xFF1C2C23);
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextSecondary = Color(0xFF8C9E94);
  static const Color darkTextMuted = Color(0xFF5A6E63);

  // Dark Mode Electric Lime Accents (from Dark Mode Mockup)
  static const Color limeAccent = Color(0xFF84CC16);
  static const Color limeAccentLight = Color(0xFFA3E635);
  static const Color limeTrack = Color(0xFF14261C);
  static const Color darkHeroBorder = Color(0xFF1B4D31);
  static const Color darkHeroGradientStart = Color(0xFF0F3822);
  static const Color darkHeroGradientMiddle = Color(0xFF0A2617);
  static const Color darkHeroGradientEnd = Color(0xFF061A0F);

  // Surface colors
  static const Color cardSurface = Colors.white;
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Primary Palette
  static const Color primaryTeal = Color(0xFF00C9A7);
  static const Color cyanAccent = Color(0xFF0A9CB5);
  static const Color deepTeal = Color(0xFF0B6E83);
  static const Color brightMint = Color(0xFF17C3B2);
  static const Color greenAccent = Color(0xFF2ED573);

  // Hero Card Gradient
  static const Color heroGradientStart = Color(0xFF17B6DD);
  static const Color heroGradientMiddle = Color(0xFF0E869E);
  static const Color heroGradientEnd = Color(0xFF007E93);

  // KPI Specific Colors
  static const Color caloriesOrange = Color(0xFFFF8A3D);
  static const Color caloriesPeach = Color(0xFFFFEDD5);
  static const Color caloriesWave = Color(0xFFFDBA74);

  static const Color distanceBlue = Color(0xFF3B9BFF);
  static const Color distanceBlueLight = Color(0xFFEFF6FF);
  static const Color distanceWave = Color(0xFF93C5FD);

  static const Color activeTimeGreen = Color(0xFF2ED573);
  static const Color activeTimeGreenLight = Color(0xFFECFDF5);
  static const Color activeTimeWave = Color(0xFF6EE7B7);

  // Trophy / Gold Accents
  static const Color goldTrophy = Color(0xFFF59E0B);
  static const Color goldLight = Color(0xFFFFF8E6);
  static const Color premiumAmber = Color(0xFF92400E);
  static const Color premiumAmberBg = Color(0xFFFEF3C7);
  static const Color premiumAmberBorder = Color(0xFFFDE68A);

  // Status / Badges
  static const Color redDotBadge = Color(0xFFEF4444);
  static const Color gpsGreenText = Color(0xFF10B981);
  static const Color gpsGreenBg = Color(0xFFECFDF5);

  // Card Shadow
  static List<BoxShadow> get softCardShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get buttonGlowShadow => [
        BoxShadow(
          color: primaryTeal.withValues(alpha: 0.35),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];
}

class StepTrackerTheme {
  static const LinearGradient pageBackgroundGradient = LinearGradient(
    colors: [
      StepTrackerColors.backgroundLightTop,
      StepTrackerColors.backgroundLightBottom,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkPageBackgroundGradient = LinearGradient(
    colors: [
      StepTrackerColors.darkBackgroundTop,
      StepTrackerColors.darkBackgroundBottom,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    colors: [
      StepTrackerColors.darkHeroGradientStart,
      StepTrackerColors.darkHeroGradientMiddle,
      StepTrackerColors.darkHeroGradientEnd,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(22));
  static const BorderRadius heroCardRadius = BorderRadius.all(Radius.circular(24));
  static const BorderRadius pillRadius = BorderRadius.all(Radius.circular(16));
}
