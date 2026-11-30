import 'package:flutter/material.dart';

/// ThemeExtension for theme-driven styling across Light and Dark modes.
/// Widgets consume this via `context.appColors` or `Theme.of(context).extension<AppColorsExtension>()!`.
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  // Screen Backgrounds
  final Color background;
  final Color backgroundGradientEnd;
  final bool hasGradientBackground;

  // Card Surfaces & Borders
  final Color cardBackground;
  final Color cardBorder;
  final double cardBorderWidth;
  final List<BoxShadow> cardShadow;

  // Brand Greens & Lime Accents
  final Color primaryDarkGreenStart;
  final Color primaryDarkGreenEnd;
  final Color softGreenFill;
  final Color limeAccent;

  // Typography
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  // Segmented Period Selector
  final Color periodSelectorBg;
  final Color periodSelectedBg;
  final Color periodSelectedText;
  final Color periodUnselectedText;

  // This Week Card (Shared dark forest gradient with white text)
  final LinearGradient thisWeekGradient;
  final Color thisWeekTextPrimary;
  final Color thisWeekTextSecondary;
  final Color thisWeekDivider;
  final Color thisWeekProgressBarBg;
  final Color thisWeekProgressFill;

  // Day Selector Chips
  final Color dayChipCompletedBg;
  final Color dayChipCompletedCheck;
  final Color dayChipCompletedText;
  final Color dayChipSelectedBg;
  final Color dayChipSelectedText;
  final Color dayChipSelectedCheck;
  final Color dayChipUpcomingBg;
  final Color dayChipUpcomingBorder;
  final Color dayChipUpcomingText;
  final Color dayChipUpcomingCircle;

  // Daily Activity Header & Sort
  final Color sortActionColor;

  // Activity Card Details
  final Color dateBadgeBg;
  final Color dateBadgeWeekdayText;
  final Color dateBadgeDayText;
  final Color dateBadgeMonthText;
  final Color verticalDividerColor;
  final Color statIconColor;
  final Color statValueColor;
  final Color statUnitColor;
  final Color statCaloriesColor;
  final Color statPinColor;
  final Color cardProgressBarBg;
  final Color cardProgressBarFill;
  final Color circleButtonBg;
  final Color circleButtonIcon;

  // Bottom Nav Bar
  final Color bottomNavBg;
  final Color bottomNavBorder;
  final Color bottomNavActivePillBg;
  final Color bottomNavActiveItemColor;
  final Color bottomNavInactiveItemColor;

  // Challenges & Rewards Specific Tokens
  final Color xpCardBg;
  final Color xpCardBorder;
  final Color statTileBg;
  final Color statTileStreakTint;
  final Color statTileBadgesTint;
  final Color statTileChallengesTint;
  final Color statTileRewardsTint;
  final Color coinGold;
  final Color coinChipBg;
  final Color challengeDailyCardBg;
  final Color challengeCardBg;
  final Color viewAllActionColor;
  final Color selectedChallengesTabBg;
  final Color selectedChallengesTabText;
  final Color unselectedChallengesTabBg;
  final Color unselectedChallengesTabText;

  // Profile Specific Tokens
  final LinearGradient profileCardGradient;
  final Color profileCardBorder;
  final Color profileSettingsBtnBg;
  final Color profileSettingsBtnIcon;
  final Color profileAvatarEditBg;
  final Color profileAvatarEditIcon;
  final Color profileLevelChipBg;
  final Color profileLevelChipBorder;
  final Color profileLevelChipText;
  final Color profileDiagnosticHeightBg;
  final Color profileDiagnosticHeightIconHolder;
  final Color profileDiagnosticHeightAccent;
  final Color profileDiagnosticWeightBg;
  final Color profileDiagnosticWeightIconHolder;
  final Color profileDiagnosticWeightAccent;
  final Color profileDiagnosticAgeGenderBg;
  final Color profileDiagnosticAgeGenderIconHolder;
  final Color profileDiagnosticAgeGenderAccent;
  final Color profileDiagnosticGoalBg;
  final Color profileDiagnosticGoalIconHolder;
  final Color profileDiagnosticGoalAccent;
  final Color profileMenuBmiIconHolder;
  final Color profileMenuBmiAccent;
  final Color profileMenuReportsIconHolder;
  final Color profileMenuReportsAccent;

  // Home Screen Specific Tokens
  final Color homeWordmarkTracker;
  final Color homePremiumPillBg;
  final Color homePremiumPillBorder;
  final Color homePremiumPillText;
  final Color homeHeaderBtnBg;
  final Color homeHeaderBtnBorder;
  final Color homeHeaderBtnIcon;

  final LinearGradient homeStepsCardGradient;
  final Color homeStepsProgressFill;
  final Color homeStepsProgressBarTrack;
  final Color homeStepsRingTrack;

  final LinearGradient homeStatCaloriesGradient;
  final Color homeStatCaloriesBorder;
  final Color homeStatCaloriesWave;
  final Color homeStatCaloriesIcon;

  final LinearGradient homeStatDistanceGradient;
  final Color homeStatDistanceBorder;
  final Color homeStatDistanceWave;
  final Color homeStatDistanceIcon;

  final LinearGradient homeStatActiveTimeGradient;
  final Color homeStatActiveTimeBorder;
  final Color homeStatActiveTimeWave;
  final Color homeStatActiveTimeIcon;

  final Color homeGpsPillBg;
  final Color homeGpsPillText;
  final Color homeMapBg;
  final Color homeMapRoad;
  final Color homeMapPark;
  final Color homeMapRouteGlow;
  final Color homeMapOverlayBarBg;
  final Color homeMapOverlayBarBorder;

  final Color homeWeeklyBarNormal;
  final LinearGradient homeWeeklyBarHighlight;
  final Color homeTooltipBg;
  final Color homeTooltipText;

  final LinearGradient homeStreakBannerGradient;
  final Color homeStreakPillBg;
  final Color homeStreakPillText;

  const AppColorsExtension({
    required this.background,
    required this.backgroundGradientEnd,
    required this.hasGradientBackground,
    required this.cardBackground,
    required this.cardBorder,
    required this.cardBorderWidth,
    required this.cardShadow,
    required this.primaryDarkGreenStart,
    required this.primaryDarkGreenEnd,
    required this.softGreenFill,
    required this.limeAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.periodSelectorBg,
    required this.periodSelectedBg,
    required this.periodSelectedText,
    required this.periodUnselectedText,
    required this.thisWeekGradient,
    required this.thisWeekTextPrimary,
    required this.thisWeekTextSecondary,
    required this.thisWeekDivider,
    required this.thisWeekProgressBarBg,
    required this.thisWeekProgressFill,
    required this.dayChipCompletedBg,
    required this.dayChipCompletedCheck,
    required this.dayChipCompletedText,
    required this.dayChipSelectedBg,
    required this.dayChipSelectedText,
    required this.dayChipSelectedCheck,
    required this.dayChipUpcomingBg,
    required this.dayChipUpcomingBorder,
    required this.dayChipUpcomingText,
    required this.dayChipUpcomingCircle,
    required this.sortActionColor,
    required this.dateBadgeBg,
    required this.dateBadgeWeekdayText,
    required this.dateBadgeDayText,
    required this.dateBadgeMonthText,
    required this.verticalDividerColor,
    required this.statIconColor,
    required this.statValueColor,
    required this.statUnitColor,
    required this.statCaloriesColor,
    required this.statPinColor,
    required this.cardProgressBarBg,
    required this.cardProgressBarFill,
    required this.circleButtonBg,
    required this.circleButtonIcon,
    required this.bottomNavBg,
    required this.bottomNavBorder,
    required this.bottomNavActivePillBg,
    required this.bottomNavActiveItemColor,
    required this.bottomNavInactiveItemColor,
    required this.xpCardBg,
    required this.xpCardBorder,
    required this.statTileBg,
    required this.statTileStreakTint,
    required this.statTileBadgesTint,
    required this.statTileChallengesTint,
    required this.statTileRewardsTint,
    required this.coinGold,
    required this.coinChipBg,
    required this.challengeDailyCardBg,
    required this.challengeCardBg,
    required this.viewAllActionColor,
    required this.selectedChallengesTabBg,
    required this.selectedChallengesTabText,
    required this.unselectedChallengesTabBg,
    required this.unselectedChallengesTabText,
    // Profile
    required this.profileCardGradient,
    required this.profileCardBorder,
    required this.profileSettingsBtnBg,
    required this.profileSettingsBtnIcon,
    required this.profileAvatarEditBg,
    required this.profileAvatarEditIcon,
    required this.profileLevelChipBg,
    required this.profileLevelChipBorder,
    required this.profileLevelChipText,
    required this.profileDiagnosticHeightBg,
    required this.profileDiagnosticHeightIconHolder,
    required this.profileDiagnosticHeightAccent,
    required this.profileDiagnosticWeightBg,
    required this.profileDiagnosticWeightIconHolder,
    required this.profileDiagnosticWeightAccent,
    required this.profileDiagnosticAgeGenderBg,
    required this.profileDiagnosticAgeGenderIconHolder,
    required this.profileDiagnosticAgeGenderAccent,
    required this.profileDiagnosticGoalBg,
    required this.profileDiagnosticGoalIconHolder,
    required this.profileDiagnosticGoalAccent,
    required this.profileMenuBmiIconHolder,
    required this.profileMenuBmiAccent,
    required this.profileMenuReportsIconHolder,
    required this.profileMenuReportsAccent,
    // Home Screen
    required this.homeWordmarkTracker,
    required this.homePremiumPillBg,
    required this.homePremiumPillBorder,
    required this.homePremiumPillText,
    required this.homeHeaderBtnBg,
    required this.homeHeaderBtnBorder,
    required this.homeHeaderBtnIcon,
    required this.homeStepsCardGradient,
    required this.homeStepsProgressFill,
    required this.homeStepsProgressBarTrack,
    required this.homeStepsRingTrack,
    required this.homeStatCaloriesGradient,
    required this.homeStatCaloriesBorder,
    required this.homeStatCaloriesWave,
    required this.homeStatCaloriesIcon,
    required this.homeStatDistanceGradient,
    required this.homeStatDistanceBorder,
    required this.homeStatDistanceWave,
    required this.homeStatDistanceIcon,
    required this.homeStatActiveTimeGradient,
    required this.homeStatActiveTimeBorder,
    required this.homeStatActiveTimeWave,
    required this.homeStatActiveTimeIcon,
    required this.homeGpsPillBg,
    required this.homeGpsPillText,
    required this.homeMapBg,
    required this.homeMapRoad,
    required this.homeMapPark,
    required this.homeMapRouteGlow,
    required this.homeMapOverlayBarBg,
    required this.homeMapOverlayBarBorder,
    required this.homeWeeklyBarNormal,
    required this.homeWeeklyBarHighlight,
    required this.homeTooltipBg,
    required this.homeTooltipText,
    required this.homeStreakBannerGradient,
    required this.homeStreakPillBg,
    required this.homeStreakPillText,
  });

  /// Light Mode Design Tokens
  static const AppColorsExtension light = AppColorsExtension(
    background: Color(0xFFF4F8EF),
    backgroundGradientEnd: Color(0xFFF4F8EF),
    hasGradientBackground: false,
    cardBackground: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFE5EDE0),
    cardBorderWidth: 1.0,
    cardShadow: [
      BoxShadow(
        color: Color(0x0C0B2A17),
        blurRadius: 16,
        offset: Offset(0, 4),
      ),
    ],
    primaryDarkGreenStart: Color(0xFF0F5B2E),
    primaryDarkGreenEnd: Color(0xFF17703A),
    softGreenFill: Color(0xFFE4F2D3),
    limeAccent: Color(0xFF84CC16),
    textPrimary: Color(0xFF0B2A17),
    textSecondary: Color(0xFF5B6B60),
    textMuted: Color(0xFF8A9A8F),
    periodSelectorBg: Color(0xFFEBF3E6),
    periodSelectedBg: Color(0xFF0F5B2E),
    periodSelectedText: Color(0xFFFFFFFF),
    periodUnselectedText: Color(0xFF5B6B60),
    thisWeekGradient: LinearGradient(
      colors: [Color(0xFF0F5B2E), Color(0xFF17703A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    thisWeekTextPrimary: Colors.white,
    thisWeekTextSecondary: Color(0xD8FFFFFF),
    thisWeekDivider: Color(0x28FFFFFF),
    thisWeekProgressBarBg: Color(0x33FFFFFF),
    thisWeekProgressFill: Color(0xFF84CC16),
    dayChipCompletedBg: Color(0xFFE4F2D3),
    dayChipCompletedCheck: Color(0xFF15803D),
    dayChipCompletedText: Color(0xFF0B2A17),
    dayChipSelectedBg: Color(0xFF0F5B2E),
    dayChipSelectedText: Colors.white,
    dayChipSelectedCheck: Colors.white,
    dayChipUpcomingBg: Colors.transparent,
    dayChipUpcomingBorder: Color(0xFFDCE6D5),
    dayChipUpcomingText: Color(0xFF0B2A17),
    dayChipUpcomingCircle: Color(0xFFBAC7B3),
    sortActionColor: Color(0xFF0B2A17),
    dateBadgeBg: Color(0xFFE4F2D3),
    dateBadgeWeekdayText: Color(0xFF5B6B60),
    dateBadgeDayText: Color(0xFF0B2A17),
    dateBadgeMonthText: Color(0xFF5B6B60),
    verticalDividerColor: Color(0xFFE5EDE0),
    statIconColor: Color(0xFF84CC16),
    statValueColor: Color(0xFF0B2A17),
    statUnitColor: Color(0xFF5B6B60),
    statCaloriesColor: Color(0xFFFF7A29),
    statPinColor: Color(0xFF84CC16),
    cardProgressBarBg: Color(0xFFE8EFE3),
    cardProgressBarFill: Color(0xFF84CC16),
    circleButtonBg: Color(0xFFE4F2D3),
    circleButtonIcon: Color(0xFF0F5B2E),
    bottomNavBg: Colors.white,
    bottomNavBorder: Color(0xFFE5EDE0),
    bottomNavActivePillBg: Color(0xFFE4F2D3),
    bottomNavActiveItemColor: Color(0xFF0F5B2E),
    bottomNavInactiveItemColor: Color(0xFF5B6B60),
    // Challenges & Rewards
    xpCardBg: Color(0xFFEAF5DC),
    xpCardBorder: Color(0xFF4CAF28),
    statTileBg: Colors.white,
    statTileStreakTint: Color(0xFFFFEDD5),
    statTileBadgesTint: Color(0xFFFEF3C7),
    statTileChallengesTint: Color(0xFFEDE9FE),
    statTileRewardsTint: Color(0xFFE0F2FE),
    coinGold: Color(0xFFF59E0B),
    coinChipBg: Colors.white,
    challengeDailyCardBg: Color(0xFFEAF5DC),
    challengeCardBg: Colors.white,
    viewAllActionColor: Color(0xFF1B7A34),
    selectedChallengesTabBg: Color(0xFF1B7A34),
    selectedChallengesTabText: Colors.white,
    unselectedChallengesTabBg: Color(0xFFE6EFE1),
    unselectedChallengesTabText: Color(0xFF5B6B60),
    // Profile
    profileCardGradient: LinearGradient(
      colors: [Color(0xFFE4F4D0), Color(0xFFF1F9E6)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    profileCardBorder: Color(0xFFC5E8A8),
    profileSettingsBtnBg: Color(0xFFE4F2D3),
    profileSettingsBtnIcon: Color(0xFF15803D),
    profileAvatarEditBg: Color(0xFF15803D),
    profileAvatarEditIcon: Colors.white,
    profileLevelChipBg: Color(0xFFE4F2D3),
    profileLevelChipBorder: Color(0xFF84CC16),
    profileLevelChipText: Color(0xFF0B2A17),
    profileDiagnosticHeightBg: Color(0xFFEDF9E6),
    profileDiagnosticHeightIconHolder: Color(0xFFD7F3CB),
    profileDiagnosticHeightAccent: Color(0xFF16A34A),
    profileDiagnosticWeightBg: Color(0xFFFFF4E6),
    profileDiagnosticWeightIconHolder: Color(0xFFFFE7CC),
    profileDiagnosticWeightAccent: Color(0xFFEA580C),
    profileDiagnosticAgeGenderBg: Color(0xFFE8F7FD),
    profileDiagnosticAgeGenderIconHolder: Color(0xFFCFEEFC),
    profileDiagnosticAgeGenderAccent: Color(0xFF0284C7),
    profileDiagnosticGoalBg: Color(0xFFFDEEF4),
    profileDiagnosticGoalIconHolder: Color(0xFFFADAE7),
    profileDiagnosticGoalAccent: Color(0xFFDB2777),
    profileMenuBmiIconHolder: Color(0xFFF3E8FF),
    profileMenuBmiAccent: Color(0xFF9333EA),
    profileMenuReportsIconHolder: Color(0xFFE0F2FE),
    profileMenuReportsAccent: Color(0xFF0284C7),
    // Home Screen
    homeWordmarkTracker: Color(0xFF1B7A34),
    homePremiumPillBg: Color(0xFFFEF3C7),
    homePremiumPillBorder: Color(0xFFFDE68A),
    homePremiumPillText: Color(0xFF92400E),
    homeHeaderBtnBg: Colors.white,
    homeHeaderBtnBorder: Color(0xFFE5EDE0),
    homeHeaderBtnIcon: Color(0xFF0B2A17),
    homeStepsCardGradient: LinearGradient(
      colors: [Color(0xFF0F5B2E), Color(0xFF0A3F20)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStepsProgressFill: Color(0xFF84CC16),
    homeStepsProgressBarTrack: Color(0x33FFFFFF),
    homeStepsRingTrack: Color(0x28FFFFFF),
    homeStatCaloriesGradient: LinearGradient(
      colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStatCaloriesBorder: Color(0xFFFED7AA),
    homeStatCaloriesWave: Color(0xFFFDBA74),
    homeStatCaloriesIcon: Color(0xFFFF7A29),
    homeStatDistanceGradient: LinearGradient(
      colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStatDistanceBorder: Color(0xFFBAE6FD),
    homeStatDistanceWave: Color(0xFF93C5FD),
    homeStatDistanceIcon: Color(0xFF0284C7),
    homeStatActiveTimeGradient: LinearGradient(
      colors: [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStatActiveTimeBorder: Color(0xFFBBF7D0),
    homeStatActiveTimeWave: Color(0xFF86EFAC),
    homeStatActiveTimeIcon: Color(0xFF16A34A),
    homeGpsPillBg: Color(0xFFDCFCE7),
    homeGpsPillText: Color(0xFF15803D),
    homeMapBg: Color(0xFFF1F5F0),
    homeMapRoad: Colors.white,
    homeMapPark: Color(0xFFE2EED9),
    homeMapRouteGlow: Color(0xFF84CC16),
    homeMapOverlayBarBg: Color(0xF5FFFFFF),
    homeMapOverlayBarBorder: Color(0xFFE5EDE0),
    homeWeeklyBarNormal: Color(0xFF84CC16),
    homeWeeklyBarHighlight: LinearGradient(
      colors: [Color(0xFF0F5B2E), Color(0xFF17703A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    homeTooltipBg: Color(0xFF2E7D32),
    homeTooltipText: Colors.white,
    homeStreakBannerGradient: LinearGradient(
      colors: [Color(0xFFF0FDF4), Color(0xFFE4F4D0)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
    homeStreakPillBg: Color(0xFF15803D),
    homeStreakPillText: Colors.white,
  );

  /// Dark Mode Design Tokens
  static const AppColorsExtension dark = AppColorsExtension(
    background: Color(0xFF07130D),
    backgroundGradientEnd: Color(0xFF0B1F14),
    hasGradientBackground: true,
    cardBackground: Color(0xFF0F2A1B),
    cardBorder: Color(0x40A3E635), // ~25% opacity lime
    cardBorderWidth: 1.0,
    cardShadow: [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 16,
        offset: Offset(0, 4),
      ),
    ],
    primaryDarkGreenStart: Color(0xFF0F5B2E),
    primaryDarkGreenEnd: Color(0xFF17703A),
    softGreenFill: Color(0xFF12341F),
    limeAccent: Color(0xFFA3E635),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF6B7280),
    periodSelectorBg: Color(0xFF0A1E13),
    periodSelectedBg: Color(0xFFA3E635),
    periodSelectedText: Color(0xFF07130D),
    periodUnselectedText: Color(0xFF9CA3AF),
    thisWeekGradient: LinearGradient(
      colors: [Color(0xFF0D4322), Color(0xFF14532D)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    thisWeekTextPrimary: Colors.white,
    thisWeekTextSecondary: Color(0xD8FFFFFF),
    thisWeekDivider: Color(0x28FFFFFF),
    thisWeekProgressBarBg: Color(0x33FFFFFF),
    thisWeekProgressFill: Color(0xFFA3E635),
    dayChipCompletedBg: Color(0xFF12341F),
    dayChipCompletedCheck: Color(0xFFA3E635),
    dayChipCompletedText: Colors.white,
    dayChipSelectedBg: Color(0xFFA3E635),
    dayChipSelectedText: Color(0xFF07130D),
    dayChipSelectedCheck: Color(0xFF07130D),
    dayChipUpcomingBg: Colors.transparent,
    dayChipUpcomingBorder: Color(0xFF1A402A),
    dayChipUpcomingText: Colors.white,
    dayChipUpcomingCircle: Color(0xFF4B5563),
    sortActionColor: Color(0xFFA3E635),
    dateBadgeBg: Color(0xFF12341F),
    dateBadgeWeekdayText: Color(0xFF9CA3AF),
    dateBadgeDayText: Colors.white,
    dateBadgeMonthText: Color(0xFF9CA3AF),
    verticalDividerColor: Color(0x20A3E635),
    statIconColor: Color(0xFFA3E635),
    statValueColor: Colors.white,
    statUnitColor: Color(0xFF9CA3AF),
    statCaloriesColor: Color(0xFFFF8A3D),
    statPinColor: Color(0xFFA3E635),
    cardProgressBarBg: Color(0xFF163825),
    cardProgressBarFill: Color(0xFFA3E635),
    circleButtonBg: Color(0xFF12341F),
    circleButtonIcon: Color(0xFFA3E635),
    bottomNavBg: Color(0xFF0F2A1B),
    bottomNavBorder: Color(0x33A3E635),
    bottomNavActivePillBg: Color(0xFF12341F),
    bottomNavActiveItemColor: Color(0xFFA3E635),
    bottomNavInactiveItemColor: Color(0xFF9CA3AF),
    // Challenges & Rewards
    xpCardBg: Color(0xFF0F2A1B),
    xpCardBorder: Color(0xFFA3E635),
    statTileBg: Color(0xFF12341F),
    statTileStreakTint: Color(0xFF331A0F),
    statTileBadgesTint: Color(0xFF33290D),
    statTileChallengesTint: Color(0xFF22173B),
    statTileRewardsTint: Color(0xFF0F2436),
    coinGold: Color(0xFFFBBF24),
    coinChipBg: Color(0xFF143824),
    challengeDailyCardBg: Color(0xFF0F2A1B),
    challengeCardBg: Color(0xFF0F2A1B),
    viewAllActionColor: Color(0xFFA3E635),
    selectedChallengesTabBg: Color(0xFFA3E635),
    selectedChallengesTabText: Color(0xFF07130D),
    unselectedChallengesTabBg: Colors.transparent,
    unselectedChallengesTabText: Color(0xFF9CA3AF),
    // Profile
    profileCardGradient: LinearGradient(
      colors: [Color(0xFF0F3D22), Color(0xFF0B2A17)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    profileCardBorder: Color(0xFFA3E635),
    profileSettingsBtnBg: Color(0xFF12341F),
    profileSettingsBtnIcon: Color(0xFFA3E635),
    profileAvatarEditBg: Color(0xFFA3E635),
    profileAvatarEditIcon: Color(0xFF07130D),
    profileLevelChipBg: Color(0xFF12341F),
    profileLevelChipBorder: Color(0xFFA3E635),
    profileLevelChipText: Colors.white,
    profileDiagnosticHeightBg: Color(0xFF0F2A1B),
    profileDiagnosticHeightIconHolder: Color(0xFF133822),
    profileDiagnosticHeightAccent: Color(0xFF4ADE80),
    profileDiagnosticWeightBg: Color(0xFF0F2A1B),
    profileDiagnosticWeightIconHolder: Color(0xFF382613),
    profileDiagnosticWeightAccent: Color(0xFFFB923C),
    profileDiagnosticAgeGenderBg: Color(0xFF0F2A1B),
    profileDiagnosticAgeGenderIconHolder: Color(0xFF102E3D),
    profileDiagnosticAgeGenderAccent: Color(0xFF38BDF8),
    profileDiagnosticGoalBg: Color(0xFF0F2A1B),
    profileDiagnosticGoalIconHolder: Color(0xFF331633),
    profileDiagnosticGoalAccent: Color(0xFFC084FC),
    profileMenuBmiIconHolder: Color(0xFF261638),
    profileMenuBmiAccent: Color(0xFFC084FC),
    profileMenuReportsIconHolder: Color(0xFF0F2C3D),
    profileMenuReportsAccent: Color(0xFF38BDF8),
    // Home Screen
    homeWordmarkTracker: Color(0xFFA3E635),
    homePremiumPillBg: Color(0xFF16251A),
    homePremiumPillBorder: Color(0x80F59E0B),
    homePremiumPillText: Color(0xFFFBBF24),
    homeHeaderBtnBg: Color(0xFF12341F),
    homeHeaderBtnBorder: Color(0x33A3E635),
    homeHeaderBtnIcon: Colors.white,
    homeStepsCardGradient: LinearGradient(
      colors: [Color(0xFF0B331A), Color(0xFF072111)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStepsProgressFill: Color(0xFFA3E635),
    homeStepsProgressBarTrack: Color(0x28FFFFFF),
    homeStepsRingTrack: Color(0x20A3E635),
    homeStatCaloriesGradient: LinearGradient(
      colors: [Color(0xFF26190F), Color(0xFF1A110A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStatCaloriesBorder: Color(0x55F59E0B),
    homeStatCaloriesWave: Color(0x66F59E0B),
    homeStatCaloriesIcon: Color(0xFFFF8A3D),
    homeStatDistanceGradient: LinearGradient(
      colors: [Color(0xFF0B2233), Color(0xFF071724)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStatDistanceBorder: Color(0x5538BDF8),
    homeStatDistanceWave: Color(0x6638BDF8),
    homeStatDistanceIcon: Color(0xFF38BDF8),
    homeStatActiveTimeGradient: LinearGradient(
      colors: [Color(0xFF0D2919), Color(0xFF081C10)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    homeStatActiveTimeBorder: Color(0x554ADE80),
    homeStatActiveTimeWave: Color(0x664ADE80),
    homeStatActiveTimeIcon: Color(0xFF4ADE80),
    homeGpsPillBg: Color(0xFF12341F),
    homeGpsPillText: Color(0xFFA3E635),
    homeMapBg: Color(0xFF0A1C12),
    homeMapRoad: Color(0xFF132B1D),
    homeMapPark: Color(0xFF0F3820),
    homeMapRouteGlow: Color(0xFFA3E635),
    homeMapOverlayBarBg: Color(0xF50B2215),
    homeMapOverlayBarBorder: Color(0x33A3E635),
    homeWeeklyBarNormal: Color(0xFF4ADE80),
    homeWeeklyBarHighlight: LinearGradient(
      colors: [Color(0xFFA3E635), Color(0xFF65A30D)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    homeTooltipBg: Color(0xFFA3E635),
    homeTooltipText: Color(0xFF07130D),
    homeStreakBannerGradient: LinearGradient(
      colors: [Color(0xFF0E2F1B), Color(0xFF0A2214)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
    homeStreakPillBg: Color(0xFFA3E635),
    homeStreakPillText: Color(0xFF07130D),
  );

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? background,
    Color? backgroundGradientEnd,
    bool? hasGradientBackground,
    Color? cardBackground,
    Color? cardBorder,
    double? cardBorderWidth,
    List<BoxShadow>? cardShadow,
    Color? primaryDarkGreenStart,
    Color? primaryDarkGreenEnd,
    Color? softGreenFill,
    Color? limeAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? periodSelectorBg,
    Color? periodSelectedBg,
    Color? periodSelectedText,
    Color? periodUnselectedText,
    LinearGradient? thisWeekGradient,
    Color? thisWeekTextPrimary,
    Color? thisWeekTextSecondary,
    Color? thisWeekDivider,
    Color? thisWeekProgressBarBg,
    Color? thisWeekProgressFill,
    Color? dayChipCompletedBg,
    Color? dayChipCompletedCheck,
    Color? dayChipCompletedText,
    Color? dayChipSelectedBg,
    Color? dayChipSelectedText,
    Color? dayChipSelectedCheck,
    Color? dayChipUpcomingBg,
    Color? dayChipUpcomingBorder,
    Color? dayChipUpcomingText,
    Color? dayChipUpcomingCircle,
    Color? sortActionColor,
    Color? dateBadgeBg,
    Color? dateBadgeWeekdayText,
    Color? dateBadgeDayText,
    Color? dateBadgeMonthText,
    Color? verticalDividerColor,
    Color? statIconColor,
    Color? statValueColor,
    Color? statUnitColor,
    Color? statCaloriesColor,
    Color? statPinColor,
    Color? cardProgressBarBg,
    Color? cardProgressBarFill,
    Color? circleButtonBg,
    Color? circleButtonIcon,
    Color? bottomNavBg,
    Color? bottomNavBorder,
    Color? bottomNavActivePillBg,
    Color? bottomNavActiveItemColor,
    Color? bottomNavInactiveItemColor,
    Color? xpCardBg,
    Color? xpCardBorder,
    Color? statTileBg,
    Color? statTileStreakTint,
    Color? statTileBadgesTint,
    Color? statTileChallengesTint,
    Color? statTileRewardsTint,
    Color? coinGold,
    Color? coinChipBg,
    Color? challengeDailyCardBg,
    Color? challengeCardBg,
    Color? viewAllActionColor,
    Color? selectedChallengesTabBg,
    Color? selectedChallengesTabText,
    Color? unselectedChallengesTabBg,
    Color? unselectedChallengesTabText,
    // Profile
    LinearGradient? profileCardGradient,
    Color? profileCardBorder,
    Color? profileSettingsBtnBg,
    Color? profileSettingsBtnIcon,
    Color? profileAvatarEditBg,
    Color? profileAvatarEditIcon,
    Color? profileLevelChipBg,
    Color? profileLevelChipBorder,
    Color? profileLevelChipText,
    Color? profileDiagnosticHeightBg,
    Color? profileDiagnosticHeightIconHolder,
    Color? profileDiagnosticHeightAccent,
    Color? profileDiagnosticWeightBg,
    Color? profileDiagnosticWeightIconHolder,
    Color? profileDiagnosticWeightAccent,
    Color? profileDiagnosticAgeGenderBg,
    Color? profileDiagnosticAgeGenderIconHolder,
    Color? profileDiagnosticAgeGenderAccent,
    Color? profileDiagnosticGoalBg,
    Color? profileDiagnosticGoalIconHolder,
    Color? profileDiagnosticGoalAccent,
    Color? profileMenuBmiIconHolder,
    Color? profileMenuBmiAccent,
    Color? profileMenuReportsIconHolder,
    Color? profileMenuReportsAccent,
    // Home Screen
    Color? homeWordmarkTracker,
    Color? homePremiumPillBg,
    Color? homePremiumPillBorder,
    Color? homePremiumPillText,
    Color? homeHeaderBtnBg,
    Color? homeHeaderBtnBorder,
    Color? homeHeaderBtnIcon,
    LinearGradient? homeStepsCardGradient,
    Color? homeStepsProgressFill,
    Color? homeStepsProgressBarTrack,
    Color? homeStepsRingTrack,
    LinearGradient? homeStatCaloriesGradient,
    Color? homeStatCaloriesBorder,
    Color? homeStatCaloriesWave,
    Color? homeStatCaloriesIcon,
    LinearGradient? homeStatDistanceGradient,
    Color? homeStatDistanceBorder,
    Color? homeStatDistanceWave,
    Color? homeStatDistanceIcon,
    LinearGradient? homeStatActiveTimeGradient,
    Color? homeStatActiveTimeBorder,
    Color? homeStatActiveTimeWave,
    Color? homeStatActiveTimeIcon,
    Color? homeGpsPillBg,
    Color? homeGpsPillText,
    Color? homeMapBg,
    Color? homeMapRoad,
    Color? homeMapPark,
    Color? homeMapRouteGlow,
    Color? homeMapOverlayBarBg,
    Color? homeMapOverlayBarBorder,
    Color? homeWeeklyBarNormal,
    LinearGradient? homeWeeklyBarHighlight,
    Color? homeTooltipBg,
    Color? homeTooltipText,
    LinearGradient? homeStreakBannerGradient,
    Color? homeStreakPillBg,
    Color? homeStreakPillText,
  }) {
    return AppColorsExtension(
      background: background ?? this.background,
      backgroundGradientEnd: backgroundGradientEnd ?? this.backgroundGradientEnd,
      hasGradientBackground: hasGradientBackground ?? this.hasGradientBackground,
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      cardBorderWidth: cardBorderWidth ?? this.cardBorderWidth,
      cardShadow: cardShadow ?? this.cardShadow,
      primaryDarkGreenStart: primaryDarkGreenStart ?? this.primaryDarkGreenStart,
      primaryDarkGreenEnd: primaryDarkGreenEnd ?? this.primaryDarkGreenEnd,
      softGreenFill: softGreenFill ?? this.softGreenFill,
      limeAccent: limeAccent ?? this.limeAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      periodSelectorBg: periodSelectorBg ?? this.periodSelectorBg,
      periodSelectedBg: periodSelectedBg ?? this.periodSelectedBg,
      periodSelectedText: periodSelectedText ?? this.periodSelectedText,
      periodUnselectedText: periodUnselectedText ?? this.periodUnselectedText,
      thisWeekGradient: thisWeekGradient ?? this.thisWeekGradient,
      thisWeekTextPrimary: thisWeekTextPrimary ?? this.thisWeekTextPrimary,
      thisWeekTextSecondary: thisWeekTextSecondary ?? this.thisWeekTextSecondary,
      thisWeekDivider: thisWeekDivider ?? this.thisWeekDivider,
      thisWeekProgressBarBg: thisWeekProgressBarBg ?? this.thisWeekProgressBarBg,
      thisWeekProgressFill: thisWeekProgressFill ?? this.thisWeekProgressFill,
      dayChipCompletedBg: dayChipCompletedBg ?? this.dayChipCompletedBg,
      dayChipCompletedCheck: dayChipCompletedCheck ?? this.dayChipCompletedCheck,
      dayChipCompletedText: dayChipCompletedText ?? this.dayChipCompletedText,
      dayChipSelectedBg: dayChipSelectedBg ?? this.dayChipSelectedBg,
      dayChipSelectedText: dayChipSelectedText ?? this.dayChipSelectedText,
      dayChipSelectedCheck: dayChipSelectedCheck ?? this.dayChipSelectedCheck,
      dayChipUpcomingBg: dayChipUpcomingBg ?? this.dayChipUpcomingBg,
      dayChipUpcomingBorder: dayChipUpcomingBorder ?? this.dayChipUpcomingBorder,
      dayChipUpcomingText: dayChipUpcomingText ?? this.dayChipUpcomingText,
      dayChipUpcomingCircle: dayChipUpcomingCircle ?? this.dayChipUpcomingCircle,
      sortActionColor: sortActionColor ?? this.sortActionColor,
      dateBadgeBg: dateBadgeBg ?? this.dateBadgeBg,
      dateBadgeWeekdayText: dateBadgeWeekdayText ?? this.dateBadgeWeekdayText,
      dateBadgeDayText: dateBadgeDayText ?? this.dateBadgeDayText,
      dateBadgeMonthText: dateBadgeMonthText ?? this.dateBadgeMonthText,
      verticalDividerColor: verticalDividerColor ?? this.verticalDividerColor,
      statIconColor: statIconColor ?? this.statIconColor,
      statValueColor: statValueColor ?? this.statValueColor,
      statUnitColor: statUnitColor ?? this.statUnitColor,
      statCaloriesColor: statCaloriesColor ?? this.statCaloriesColor,
      statPinColor: statPinColor ?? this.statPinColor,
      cardProgressBarBg: cardProgressBarBg ?? this.cardProgressBarBg,
      cardProgressBarFill: cardProgressBarFill ?? this.cardProgressBarFill,
      circleButtonBg: circleButtonBg ?? this.circleButtonBg,
      circleButtonIcon: circleButtonIcon ?? this.circleButtonIcon,
      bottomNavBg: bottomNavBg ?? this.bottomNavBg,
      bottomNavBorder: bottomNavBorder ?? this.bottomNavBorder,
      bottomNavActivePillBg: bottomNavActivePillBg ?? this.bottomNavActivePillBg,
      bottomNavActiveItemColor: bottomNavActiveItemColor ?? this.bottomNavActiveItemColor,
      bottomNavInactiveItemColor: bottomNavInactiveItemColor ?? this.bottomNavInactiveItemColor,
      xpCardBg: xpCardBg ?? this.xpCardBg,
      xpCardBorder: xpCardBorder ?? this.xpCardBorder,
      statTileBg: statTileBg ?? this.statTileBg,
      statTileStreakTint: statTileStreakTint ?? this.statTileStreakTint,
      statTileBadgesTint: statTileBadgesTint ?? this.statTileBadgesTint,
      statTileChallengesTint: statTileChallengesTint ?? this.statTileChallengesTint,
      statTileRewardsTint: statTileRewardsTint ?? this.statTileRewardsTint,
      coinGold: coinGold ?? this.coinGold,
      coinChipBg: coinChipBg ?? this.coinChipBg,
      challengeDailyCardBg: challengeDailyCardBg ?? this.challengeDailyCardBg,
      challengeCardBg: challengeCardBg ?? this.challengeCardBg,
      viewAllActionColor: viewAllActionColor ?? this.viewAllActionColor,
      selectedChallengesTabBg: selectedChallengesTabBg ?? this.selectedChallengesTabBg,
      selectedChallengesTabText: selectedChallengesTabText ?? this.selectedChallengesTabText,
      unselectedChallengesTabBg: unselectedChallengesTabBg ?? this.unselectedChallengesTabBg,
      unselectedChallengesTabText: unselectedChallengesTabText ?? this.unselectedChallengesTabText,
      // Profile
      profileCardGradient: profileCardGradient ?? this.profileCardGradient,
      profileCardBorder: profileCardBorder ?? this.profileCardBorder,
      profileSettingsBtnBg: profileSettingsBtnBg ?? this.profileSettingsBtnBg,
      profileSettingsBtnIcon: profileSettingsBtnIcon ?? this.profileSettingsBtnIcon,
      profileAvatarEditBg: profileAvatarEditBg ?? this.profileAvatarEditBg,
      profileAvatarEditIcon: profileAvatarEditIcon ?? this.profileAvatarEditIcon,
      profileLevelChipBg: profileLevelChipBg ?? this.profileLevelChipBg,
      profileLevelChipBorder: profileLevelChipBorder ?? this.profileLevelChipBorder,
      profileLevelChipText: profileLevelChipText ?? this.profileLevelChipText,
      profileDiagnosticHeightBg: profileDiagnosticHeightBg ?? this.profileDiagnosticHeightBg,
      profileDiagnosticHeightIconHolder: profileDiagnosticHeightIconHolder ?? this.profileDiagnosticHeightIconHolder,
      profileDiagnosticHeightAccent: profileDiagnosticHeightAccent ?? this.profileDiagnosticHeightAccent,
      profileDiagnosticWeightBg: profileDiagnosticWeightBg ?? this.profileDiagnosticWeightBg,
      profileDiagnosticWeightIconHolder: profileDiagnosticWeightIconHolder ?? this.profileDiagnosticWeightIconHolder,
      profileDiagnosticWeightAccent: profileDiagnosticWeightAccent ?? this.profileDiagnosticWeightAccent,
      profileDiagnosticAgeGenderBg: profileDiagnosticAgeGenderBg ?? this.profileDiagnosticAgeGenderBg,
      profileDiagnosticAgeGenderIconHolder: profileDiagnosticAgeGenderIconHolder ?? this.profileDiagnosticAgeGenderIconHolder,
      profileDiagnosticAgeGenderAccent: profileDiagnosticAgeGenderAccent ?? this.profileDiagnosticAgeGenderAccent,
      profileDiagnosticGoalBg: profileDiagnosticGoalBg ?? this.profileDiagnosticGoalBg,
      profileDiagnosticGoalIconHolder: profileDiagnosticGoalIconHolder ?? this.profileDiagnosticGoalIconHolder,
      profileDiagnosticGoalAccent: profileDiagnosticGoalAccent ?? this.profileDiagnosticGoalAccent,
      profileMenuBmiIconHolder: profileMenuBmiIconHolder ?? this.profileMenuBmiIconHolder,
      profileMenuBmiAccent: profileMenuBmiAccent ?? this.profileMenuBmiAccent,
      profileMenuReportsIconHolder: profileMenuReportsIconHolder ?? this.profileMenuReportsIconHolder,
      profileMenuReportsAccent: profileMenuReportsAccent ?? this.profileMenuReportsAccent,
      // Home Screen
      homeWordmarkTracker: homeWordmarkTracker ?? this.homeWordmarkTracker,
      homePremiumPillBg: homePremiumPillBg ?? this.homePremiumPillBg,
      homePremiumPillBorder: homePremiumPillBorder ?? this.homePremiumPillBorder,
      homePremiumPillText: homePremiumPillText ?? this.homePremiumPillText,
      homeHeaderBtnBg: homeHeaderBtnBg ?? this.homeHeaderBtnBg,
      homeHeaderBtnBorder: homeHeaderBtnBorder ?? this.homeHeaderBtnBorder,
      homeHeaderBtnIcon: homeHeaderBtnIcon ?? this.homeHeaderBtnIcon,
      homeStepsCardGradient: homeStepsCardGradient ?? this.homeStepsCardGradient,
      homeStepsProgressFill: homeStepsProgressFill ?? this.homeStepsProgressFill,
      homeStepsProgressBarTrack: homeStepsProgressBarTrack ?? this.homeStepsProgressBarTrack,
      homeStepsRingTrack: homeStepsRingTrack ?? this.homeStepsRingTrack,
      homeStatCaloriesGradient: homeStatCaloriesGradient ?? this.homeStatCaloriesGradient,
      homeStatCaloriesBorder: homeStatCaloriesBorder ?? this.homeStatCaloriesBorder,
      homeStatCaloriesWave: homeStatCaloriesWave ?? this.homeStatCaloriesWave,
      homeStatCaloriesIcon: homeStatCaloriesIcon ?? this.homeStatCaloriesIcon,
      homeStatDistanceGradient: homeStatDistanceGradient ?? this.homeStatDistanceGradient,
      homeStatDistanceBorder: homeStatDistanceBorder ?? this.homeStatDistanceBorder,
      homeStatDistanceWave: homeStatDistanceWave ?? this.homeStatDistanceWave,
      homeStatDistanceIcon: homeStatDistanceIcon ?? this.homeStatDistanceIcon,
      homeStatActiveTimeGradient: homeStatActiveTimeGradient ?? this.homeStatActiveTimeGradient,
      homeStatActiveTimeBorder: homeStatActiveTimeBorder ?? this.homeStatActiveTimeBorder,
      homeStatActiveTimeWave: homeStatActiveTimeWave ?? this.homeStatActiveTimeWave,
      homeStatActiveTimeIcon: homeStatActiveTimeIcon ?? this.homeStatActiveTimeIcon,
      homeGpsPillBg: homeGpsPillBg ?? this.homeGpsPillBg,
      homeGpsPillText: homeGpsPillText ?? this.homeGpsPillText,
      homeMapBg: homeMapBg ?? this.homeMapBg,
      homeMapRoad: homeMapRoad ?? this.homeMapRoad,
      homeMapPark: homeMapPark ?? this.homeMapPark,
      homeMapRouteGlow: homeMapRouteGlow ?? this.homeMapRouteGlow,
      homeMapOverlayBarBg: homeMapOverlayBarBg ?? this.homeMapOverlayBarBg,
      homeMapOverlayBarBorder: homeMapOverlayBarBorder ?? this.homeMapOverlayBarBorder,
      homeWeeklyBarNormal: homeWeeklyBarNormal ?? this.homeWeeklyBarNormal,
      homeWeeklyBarHighlight: homeWeeklyBarHighlight ?? this.homeWeeklyBarHighlight,
      homeTooltipBg: homeTooltipBg ?? this.homeTooltipBg,
      homeTooltipText: homeTooltipText ?? this.homeTooltipText,
      homeStreakBannerGradient: homeStreakBannerGradient ?? this.homeStreakBannerGradient,
      homeStreakPillBg: homeStreakPillBg ?? this.homeStreakPillBg,
      homeStreakPillText: homeStreakPillText ?? this.homeStreakPillText,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      background: Color.lerp(background, other.background, t)!,
      backgroundGradientEnd: Color.lerp(backgroundGradientEnd, other.backgroundGradientEnd, t)!,
      hasGradientBackground: t < 0.5 ? hasGradientBackground : other.hasGradientBackground,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardBorderWidth: cardBorderWidth + (other.cardBorderWidth - cardBorderWidth) * t,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      primaryDarkGreenStart: Color.lerp(primaryDarkGreenStart, other.primaryDarkGreenStart, t)!,
      primaryDarkGreenEnd: Color.lerp(primaryDarkGreenEnd, other.primaryDarkGreenEnd, t)!,
      softGreenFill: Color.lerp(softGreenFill, other.softGreenFill, t)!,
      limeAccent: Color.lerp(limeAccent, other.limeAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      periodSelectorBg: Color.lerp(periodSelectorBg, other.periodSelectorBg, t)!,
      periodSelectedBg: Color.lerp(periodSelectedBg, other.periodSelectedBg, t)!,
      periodSelectedText: Color.lerp(periodSelectedText, other.periodSelectedText, t)!,
      periodUnselectedText: Color.lerp(periodUnselectedText, other.periodUnselectedText, t)!,
      thisWeekGradient: LinearGradient.lerp(thisWeekGradient, other.thisWeekGradient, t)!,
      thisWeekTextPrimary: Color.lerp(thisWeekTextPrimary, other.thisWeekTextPrimary, t)!,
      thisWeekTextSecondary: Color.lerp(thisWeekTextSecondary, other.thisWeekTextSecondary, t)!,
      thisWeekDivider: Color.lerp(thisWeekDivider, other.thisWeekDivider, t)!,
      thisWeekProgressBarBg: Color.lerp(thisWeekProgressBarBg, other.thisWeekProgressBarBg, t)!,
      thisWeekProgressFill: Color.lerp(thisWeekProgressFill, other.thisWeekProgressFill, t)!,
      dayChipCompletedBg: Color.lerp(dayChipCompletedBg, other.dayChipCompletedBg, t)!,
      dayChipCompletedCheck: Color.lerp(dayChipCompletedCheck, other.dayChipCompletedCheck, t)!,
      dayChipCompletedText: Color.lerp(dayChipCompletedText, other.dayChipCompletedText, t)!,
      dayChipSelectedBg: Color.lerp(dayChipSelectedBg, other.dayChipSelectedBg, t)!,
      dayChipSelectedText: Color.lerp(dayChipSelectedText, other.dayChipSelectedText, t)!,
      dayChipSelectedCheck: Color.lerp(dayChipSelectedCheck, other.dayChipSelectedCheck, t)!,
      dayChipUpcomingBg: Color.lerp(dayChipUpcomingBg, other.dayChipUpcomingBg, t)!,
      dayChipUpcomingBorder: Color.lerp(dayChipUpcomingBorder, other.dayChipUpcomingBorder, t)!,
      dayChipUpcomingText: Color.lerp(dayChipUpcomingText, other.dayChipUpcomingText, t)!,
      dayChipUpcomingCircle: Color.lerp(dayChipUpcomingCircle, other.dayChipUpcomingCircle, t)!,
      sortActionColor: Color.lerp(sortActionColor, other.sortActionColor, t)!,
      dateBadgeBg: Color.lerp(dateBadgeBg, other.dateBadgeBg, t)!,
      dateBadgeWeekdayText: Color.lerp(dateBadgeWeekdayText, other.dateBadgeWeekdayText, t)!,
      dateBadgeDayText: Color.lerp(dateBadgeDayText, other.dateBadgeDayText, t)!,
      dateBadgeMonthText: Color.lerp(dateBadgeMonthText, other.dateBadgeMonthText, t)!,
      verticalDividerColor: Color.lerp(verticalDividerColor, other.verticalDividerColor, t)!,
      statIconColor: Color.lerp(statIconColor, other.statIconColor, t)!,
      statValueColor: Color.lerp(statValueColor, other.statValueColor, t)!,
      statUnitColor: Color.lerp(statUnitColor, other.statUnitColor, t)!,
      statCaloriesColor: Color.lerp(statCaloriesColor, other.statCaloriesColor, t)!,
      statPinColor: Color.lerp(statPinColor, other.statPinColor, t)!,
      cardProgressBarBg: Color.lerp(cardProgressBarBg, other.cardProgressBarBg, t)!,
      cardProgressBarFill: Color.lerp(cardProgressBarFill, other.cardProgressBarFill, t)!,
      circleButtonBg: Color.lerp(circleButtonBg, other.circleButtonBg, t)!,
      circleButtonIcon: Color.lerp(circleButtonIcon, other.circleButtonIcon, t)!,
      bottomNavBg: Color.lerp(bottomNavBg, other.bottomNavBg, t)!,
      bottomNavBorder: Color.lerp(bottomNavBorder, other.bottomNavBorder, t)!,
      bottomNavActivePillBg: Color.lerp(bottomNavActivePillBg, other.bottomNavActivePillBg, t)!,
      bottomNavActiveItemColor: Color.lerp(bottomNavActiveItemColor, other.bottomNavActiveItemColor, t)!,
      bottomNavInactiveItemColor: Color.lerp(bottomNavInactiveItemColor, other.bottomNavInactiveItemColor, t)!,
      xpCardBg: Color.lerp(xpCardBg, other.xpCardBg, t)!,
      xpCardBorder: Color.lerp(xpCardBorder, other.xpCardBorder, t)!,
      statTileBg: Color.lerp(statTileBg, other.statTileBg, t)!,
      statTileStreakTint: Color.lerp(statTileStreakTint, other.statTileStreakTint, t)!,
      statTileBadgesTint: Color.lerp(statTileBadgesTint, other.statTileBadgesTint, t)!,
      statTileChallengesTint: Color.lerp(statTileChallengesTint, other.statTileChallengesTint, t)!,
      statTileRewardsTint: Color.lerp(statTileRewardsTint, other.statTileRewardsTint, t)!,
      coinGold: Color.lerp(coinGold, other.coinGold, t)!,
      coinChipBg: Color.lerp(coinChipBg, other.coinChipBg, t)!,
      challengeDailyCardBg: Color.lerp(challengeDailyCardBg, other.challengeDailyCardBg, t)!,
      challengeCardBg: Color.lerp(challengeCardBg, other.challengeCardBg, t)!,
      viewAllActionColor: Color.lerp(viewAllActionColor, other.viewAllActionColor, t)!,
      selectedChallengesTabBg: Color.lerp(selectedChallengesTabBg, other.selectedChallengesTabBg, t)!,
      selectedChallengesTabText: Color.lerp(selectedChallengesTabText, other.selectedChallengesTabText, t)!,
      unselectedChallengesTabBg: Color.lerp(unselectedChallengesTabBg, other.unselectedChallengesTabBg, t)!,
      unselectedChallengesTabText: Color.lerp(unselectedChallengesTabText, other.unselectedChallengesTabText, t)!,
      // Profile
      profileCardGradient: LinearGradient.lerp(profileCardGradient, other.profileCardGradient, t)!,
      profileCardBorder: Color.lerp(profileCardBorder, other.profileCardBorder, t)!,
      profileSettingsBtnBg: Color.lerp(profileSettingsBtnBg, other.profileSettingsBtnBg, t)!,
      profileSettingsBtnIcon: Color.lerp(profileSettingsBtnIcon, other.profileSettingsBtnIcon, t)!,
      profileAvatarEditBg: Color.lerp(profileAvatarEditBg, other.profileAvatarEditBg, t)!,
      profileAvatarEditIcon: Color.lerp(profileAvatarEditIcon, other.profileAvatarEditIcon, t)!,
      profileLevelChipBg: Color.lerp(profileLevelChipBg, other.profileLevelChipBg, t)!,
      profileLevelChipBorder: Color.lerp(profileLevelChipBorder, other.profileLevelChipBorder, t)!,
      profileLevelChipText: Color.lerp(profileLevelChipText, other.profileLevelChipText, t)!,
      profileDiagnosticHeightBg: Color.lerp(profileDiagnosticHeightBg, other.profileDiagnosticHeightBg, t)!,
      profileDiagnosticHeightIconHolder: Color.lerp(profileDiagnosticHeightIconHolder, other.profileDiagnosticHeightIconHolder, t)!,
      profileDiagnosticHeightAccent: Color.lerp(profileDiagnosticHeightAccent, other.profileDiagnosticHeightAccent, t)!,
      profileDiagnosticWeightBg: Color.lerp(profileDiagnosticWeightBg, other.profileDiagnosticWeightBg, t)!,
      profileDiagnosticWeightIconHolder: Color.lerp(profileDiagnosticWeightIconHolder, other.profileDiagnosticWeightIconHolder, t)!,
      profileDiagnosticWeightAccent: Color.lerp(profileDiagnosticWeightAccent, other.profileDiagnosticWeightAccent, t)!,
      profileDiagnosticAgeGenderBg: Color.lerp(profileDiagnosticAgeGenderBg, other.profileDiagnosticAgeGenderBg, t)!,
      profileDiagnosticAgeGenderIconHolder: Color.lerp(profileDiagnosticAgeGenderIconHolder, other.profileDiagnosticAgeGenderIconHolder, t)!,
      profileDiagnosticAgeGenderAccent: Color.lerp(profileDiagnosticAgeGenderAccent, other.profileDiagnosticAgeGenderAccent, t)!,
      profileDiagnosticGoalBg: Color.lerp(profileDiagnosticGoalBg, other.profileDiagnosticGoalBg, t)!,
      profileDiagnosticGoalIconHolder: Color.lerp(profileDiagnosticGoalIconHolder, other.profileDiagnosticGoalIconHolder, t)!,
      profileDiagnosticGoalAccent: Color.lerp(profileDiagnosticGoalAccent, other.profileDiagnosticGoalAccent, t)!,
      profileMenuBmiIconHolder: Color.lerp(profileMenuBmiIconHolder, other.profileMenuBmiIconHolder, t)!,
      profileMenuBmiAccent: Color.lerp(profileMenuBmiAccent, other.profileMenuBmiAccent, t)!,
      profileMenuReportsIconHolder: Color.lerp(profileMenuReportsIconHolder, other.profileMenuReportsIconHolder, t)!,
      profileMenuReportsAccent: Color.lerp(profileMenuReportsAccent, other.profileMenuReportsAccent, t)!,
      // Home Screen
      homeWordmarkTracker: Color.lerp(homeWordmarkTracker, other.homeWordmarkTracker, t)!,
      homePremiumPillBg: Color.lerp(homePremiumPillBg, other.homePremiumPillBg, t)!,
      homePremiumPillBorder: Color.lerp(homePremiumPillBorder, other.homePremiumPillBorder, t)!,
      homePremiumPillText: Color.lerp(homePremiumPillText, other.homePremiumPillText, t)!,
      homeHeaderBtnBg: Color.lerp(homeHeaderBtnBg, other.homeHeaderBtnBg, t)!,
      homeHeaderBtnBorder: Color.lerp(homeHeaderBtnBorder, other.homeHeaderBtnBorder, t)!,
      homeHeaderBtnIcon: Color.lerp(homeHeaderBtnIcon, other.homeHeaderBtnIcon, t)!,
      homeStepsCardGradient: LinearGradient.lerp(homeStepsCardGradient, other.homeStepsCardGradient, t)!,
      homeStepsProgressFill: Color.lerp(homeStepsProgressFill, other.homeStepsProgressFill, t)!,
      homeStepsProgressBarTrack: Color.lerp(homeStepsProgressBarTrack, other.homeStepsProgressBarTrack, t)!,
      homeStepsRingTrack: Color.lerp(homeStepsRingTrack, other.homeStepsRingTrack, t)!,
      homeStatCaloriesGradient: LinearGradient.lerp(homeStatCaloriesGradient, other.homeStatCaloriesGradient, t)!,
      homeStatCaloriesBorder: Color.lerp(homeStatCaloriesBorder, other.homeStatCaloriesBorder, t)!,
      homeStatCaloriesWave: Color.lerp(homeStatCaloriesWave, other.homeStatCaloriesWave, t)!,
      homeStatCaloriesIcon: Color.lerp(homeStatCaloriesIcon, other.homeStatCaloriesIcon, t)!,
      homeStatDistanceGradient: LinearGradient.lerp(homeStatDistanceGradient, other.homeStatDistanceGradient, t)!,
      homeStatDistanceBorder: Color.lerp(homeStatDistanceBorder, other.homeStatDistanceBorder, t)!,
      homeStatDistanceWave: Color.lerp(homeStatDistanceWave, other.homeStatDistanceWave, t)!,
      homeStatDistanceIcon: Color.lerp(homeStatDistanceIcon, other.homeStatDistanceIcon, t)!,
      homeStatActiveTimeGradient: LinearGradient.lerp(homeStatActiveTimeGradient, other.homeStatActiveTimeGradient, t)!,
      homeStatActiveTimeBorder: Color.lerp(homeStatActiveTimeBorder, other.homeStatActiveTimeBorder, t)!,
      homeStatActiveTimeWave: Color.lerp(homeStatActiveTimeWave, other.homeStatActiveTimeWave, t)!,
      homeStatActiveTimeIcon: Color.lerp(homeStatActiveTimeIcon, other.homeStatActiveTimeIcon, t)!,
      homeGpsPillBg: Color.lerp(homeGpsPillBg, other.homeGpsPillBg, t)!,
      homeGpsPillText: Color.lerp(homeGpsPillText, other.homeGpsPillText, t)!,
      homeMapBg: Color.lerp(homeMapBg, other.homeMapBg, t)!,
      homeMapRoad: Color.lerp(homeMapRoad, other.homeMapRoad, t)!,
      homeMapPark: Color.lerp(homeMapPark, other.homeMapPark, t)!,
      homeMapRouteGlow: Color.lerp(homeMapRouteGlow, other.homeMapRouteGlow, t)!,
      homeMapOverlayBarBg: Color.lerp(homeMapOverlayBarBg, other.homeMapOverlayBarBg, t)!,
      homeMapOverlayBarBorder: Color.lerp(homeMapOverlayBarBorder, other.homeMapOverlayBarBorder, t)!,
      homeWeeklyBarNormal: Color.lerp(homeWeeklyBarNormal, other.homeWeeklyBarNormal, t)!,
      homeWeeklyBarHighlight: LinearGradient.lerp(homeWeeklyBarHighlight, other.homeWeeklyBarHighlight, t)!,
      homeTooltipBg: Color.lerp(homeTooltipBg, other.homeTooltipBg, t)!,
      homeTooltipText: Color.lerp(homeTooltipText, other.homeTooltipText, t)!,
      homeStreakBannerGradient: LinearGradient.lerp(homeStreakBannerGradient, other.homeStreakBannerGradient, t)!,
      homeStreakPillBg: Color.lerp(homeStreakPillBg, other.homeStreakPillBg, t)!,
      homeStreakPillText: Color.lerp(homeStreakPillText, other.homeStreakPillText, t)!,
    );
  }
}

/// Convenience extension for cleaner context-based color reads.
extension AppColorsExtensionX on BuildContext {
  AppColorsExtension get appColors {
    final extension = Theme.of(this).extension<AppColorsExtension>();
    if (extension != null) return extension;
    // Fallback based on brightness if extension wasn't registered
    return Theme.of(this).brightness == Brightness.dark
        ? AppColorsExtension.dark
        : AppColorsExtension.light;
  }
}
