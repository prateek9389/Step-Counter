import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/activity_entry.dart';

/// Individual activity history card featuring date badge, landscape art,
/// 4 key metrics with dividers, and animated progress bar.
class ActivityCard extends StatefulWidget {
  final ActivityEntry activity;
  final VoidCallback? onTap;

  const ActivityCard({
    super.key,
    required this.activity,
    this.onTap,
  });

  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    );
    _progressController.forward();
  }

  @override
  void didUpdateWidget(covariant ActivityCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activity.steps != widget.activity.steps) {
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  IconData _getTimeOfDayIcon(TimeOfDayCategory category) {
    switch (category) {
      case TimeOfDayCategory.morning:
        return Icons.wb_twilight_rounded;
      case TimeOfDayCategory.afternoon:
        return Icons.wb_sunny_rounded;
      case TimeOfDayCategory.evening:
        return Icons.nightlight_round;
    }
  }

  Color _getTimeOfDayColor(TimeOfDayCategory category, bool isDark) {
    switch (category) {
      case TimeOfDayCategory.morning:
        return const Color(0xFFF59E0B);
      case TimeOfDayCategory.afternoon:
        return const Color(0xFFEAB308);
      case TimeOfDayCategory.evening:
        return const Color(0xFFFBBF24);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activity = widget.activity;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap ?? () {},
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: colors.cardBorder,
                width: colors.cardBorderWidth,
              ),
              boxShadow: colors.cardShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // Scenic background landscape illustration (trees/hills/mountains)
                  Positioned(
                    top: 4,
                    right: 42,
                    width: 140,
                    height: 80,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _CardLandscapeArtPainter(
                          variant: activity.artVariant,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ),

                  // Foreground content
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Section: Date Badge + Title/Subtitle + Chevron
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date Badge (rounded rect)
                            Container(
                              width: 48,
                              height: 64,
                              decoration: BoxDecoration(
                                color: colors.dateBadgeBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    activity.weekdayAbbr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: colors.dateBadgeWeekdayText,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    activity.dayNumber,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: colors.dateBadgeDayText,
                                      fontFamily: 'Outfit',
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    activity.monthAbbr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: colors.dateBadgeMonthText,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Thin Vertical Divider
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Container(
                                width: 1,
                                height: 56,
                                color: colors.verticalDividerColor,
                              ),
                            ),

                            // Title, Time, Activity Type
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          activity.title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: colors.textPrimary,
                                            fontFamily: 'Outfit',
                                            letterSpacing: -0.2,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Icon(
                                        _getTimeOfDayIcon(activity.timeOfDay),
                                        size: 15,
                                        color: _getTimeOfDayColor(
                                          activity.timeOfDay,
                                          isDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${activity.time} • ${activity.type}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.textSecondary,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Circular Chevron Button
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: colors.circleButtonBg,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: colors.circleButtonIcon,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // 4 Stats in a row separated by thin vertical dividers
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF0C2216).withValues(alpha: 0.5)
                                : const Color(0xFFF9FBF8),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              // 1. Steps
                              Expanded(
                                child: _buildStatItem(
                                  icon: Icons.directions_walk_rounded,
                                  iconColor: colors.statIconColor,
                                  value: activity.formattedSteps,
                                  unit: 'steps',
                                  colors: colors,
                                ),
                              ),

                              _buildStatDivider(colors),

                              // 2. Distance
                              Expanded(
                                child: _buildStatItem(
                                  icon: Icons.location_on_outlined,
                                  iconColor: colors.statPinColor,
                                  value: activity.formattedKm,
                                  unit: 'km',
                                  colors: colors,
                                ),
                              ),

                              _buildStatDivider(colors),

                              // 3. Calories
                              Expanded(
                                child: _buildStatItem(
                                  icon: Icons.local_fire_department_rounded,
                                  iconColor: colors.statCaloriesColor,
                                  value: activity.formattedKcal,
                                  unit: 'kcal',
                                  colors: colors,
                                ),
                              ),

                              _buildStatDivider(colors),

                              // 4. Duration
                              Expanded(
                                child: _buildStatItem(
                                  icon: Icons.timer_outlined,
                                  iconColor: colors.statIconColor,
                                  value: activity.durationValue,
                                  unit: activity.durationUnit,
                                  colors: colors,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Lime Progress Bar at the bottom
                        AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, child) {
                            final fillFactor =
                                activity.progress * _progressAnimation.value;
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Container(
                                height: 5,
                                width: double.infinity,
                                color: colors.cardProgressBarBg,
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: fillFactor.clamp(0.0, 1.0),
                                  child: Container(
                                    color: colors.cardProgressBarFill,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatDivider(AppColorsExtension colors) {
    return Container(
      width: 1,
      height: 26,
      color: colors.verticalDividerColor,
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String unit,
    required AppColorsExtension colors,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: iconColor),
              const SizedBox(width: 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: colors.statValueColor,
                  fontFamily: 'Outfit',
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          unit,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: colors.statUnitColor,
            fontFamily: 'Inter',
          ),
          maxLines: 1,
        ),
      ],
    );
  }
}

/// Scenic vector landscape art for the card background (hills, pine forest, or mountains)
class _CardLandscapeArtPainter extends CustomPainter {
  final LandscapeArtVariant variant;
  final bool isDark;

  const _CardLandscapeArtPainter({
    required this.variant,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (variant) {
      case LandscapeArtVariant.hills:
        _drawHillsAndTrees(canvas, w, h);
        break;
      case LandscapeArtVariant.pineForest:
        _drawPineForest(canvas, w, h);
        break;
      case LandscapeArtVariant.mountains:
        _drawMountains(canvas, w, h);
        break;
    }
  }

  void _drawHillsAndTrees(Canvas canvas, double w, double h) {
    // Soft gentle rolling hill
    final hillPath = Path();
    hillPath.moveTo(0, h * 0.9);
    hillPath.quadraticBezierTo(w * 0.4, h * 0.45, w, h * 0.7);
    hillPath.lineTo(w, h);
    hillPath.lineTo(0, h);
    hillPath.close();

    final hillPaint = Paint()
      ..color = (isDark ? const Color(0xFF133621) : const Color(0xFFD4ECD0))
          .withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hillPath, hillPaint);

    // Deciduous rounded trees
    _drawDeciduousTree(canvas, w * 0.35, h * 0.52, 14, 18);
    _drawDeciduousTree(canvas, w * 0.52, h * 0.48, 16, 20);
    _drawDeciduousTree(canvas, w * 0.70, h * 0.58, 12, 16);
  }

  void _drawDeciduousTree(Canvas canvas, double x, double y, double r, double trunkH) {
    // Trunk
    final trunkPaint = Paint()
      ..color = isDark ? const Color(0xFF2E382F) : const Color(0xFF78716C)
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(x, y), Offset(x, y + trunkH * 0.5), trunkPaint);

    // Foliage
    final foliagePaint = Paint()
      ..color = (isDark ? const Color(0xFF22C55E) : const Color(0xFF65A30D))
          .withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(x, y - 2), r * 0.7, foliagePaint);
  }

  void _drawPineForest(Canvas canvas, double w, double h) {
    // Forest hill slope
    final slope = Path();
    slope.moveTo(0, h * 0.85);
    slope.quadraticBezierTo(w * 0.5, h * 0.55, w, h * 0.65);
    slope.lineTo(w, h);
    slope.lineTo(0, h);
    slope.close();

    final slopePaint = Paint()
      ..color = (isDark ? const Color(0xFF133621) : const Color(0xFFCDE8C0))
          .withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;
    canvas.drawPath(slope, slopePaint);

    // Pine trees
    _drawPineTree(canvas, w * 0.30, h * 0.65, 12, 22);
    _drawPineTree(canvas, w * 0.45, h * 0.58, 14, 26);
    _drawPineTree(canvas, w * 0.60, h * 0.52, 16, 30);
    _drawPineTree(canvas, w * 0.76, h * 0.60, 13, 24);
  }

  void _drawPineTree(Canvas canvas, double x, double y, double w, double h) {
    final pinePaint = Paint()
      ..color = (isDark ? const Color(0xFF15803D) : const Color(0xFF15803D))
          .withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    // 3 tiered triangles
    void drawTier(double cy, double tierW, double tierH) {
      final p = Path();
      p.moveTo(x, cy - tierH);
      p.lineTo(x - tierW / 2, cy);
      p.lineTo(x + tierW / 2, cy);
      p.close();
      canvas.drawPath(p, pinePaint);
    }

    drawTier(y - h * 0.4, w * 0.6, h * 0.45);
    drawTier(y - h * 0.15, w * 0.8, h * 0.45);
    drawTier(y + h * 0.10, w, h * 0.45);
  }

  void _drawMountains(Canvas canvas, double w, double h) {
    // Jagged mountain silhouette
    final mtnPath = Path();
    mtnPath.moveTo(0, h * 0.85);
    mtnPath.lineTo(w * 0.3, h * 0.50);
    mtnPath.lineTo(w * 0.55, h * 0.68);
    mtnPath.lineTo(w * 0.8, h * 0.42);
    mtnPath.lineTo(w, h * 0.60);
    mtnPath.lineTo(w, h);
    mtnPath.lineTo(0, h);
    mtnPath.close();

    final mtnPaint = Paint()
      ..color = (isDark ? const Color(0xFF163E27) : const Color(0xFF86EFAC))
          .withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawPath(mtnPath, mtnPaint);

    // Pine trees on mountain foreground
    _drawPineTree(canvas, w * 0.65, h * 0.68, 11, 20);
    _drawPineTree(canvas, w * 0.85, h * 0.72, 10, 18);
  }

  @override
  bool shouldRepaint(covariant _CardLandscapeArtPainter oldDelegate) =>
      oldDelegate.variant != variant || oldDelegate.isDark != isDark;
}
