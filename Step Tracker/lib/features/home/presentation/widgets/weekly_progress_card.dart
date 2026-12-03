import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/home_models.dart';

class WeeklyProgressCard extends StatelessWidget {
  final WeeklyStats stats;
  final VoidCallback? onViewMore;

  const WeeklyProgressCard({
    super.key,
    required this.stats,
    this.onViewMore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 360;

    final maxSteps = stats.weekDays
        .map((e) => e.steps)
        .reduce((a, b) => a > b ? a : b);
    final chartHeight = isCompact ? 58.0 : 70.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: EdgeInsets.all(isCompact ? 14 : 16),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
          boxShadow: isDark ? null : colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        size: 20,
                        color: colors.homeWordmarkTracker,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Weekly Progress',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Outfit',
                            color: colors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onViewMore,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View More',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit',
                          color: colors.homeWordmarkTracker,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: colors.homeWordmarkTracker,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 2. Body row: Bars on left, Goals on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 7 Days Bar Chart
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: stats.weekDays.map((day) {
                      final ratio = maxSteps > 0
                          ? (day.steps / maxSteps).clamp(0.18, 1.0)
                          : 0.18;
                      final barHeight = chartHeight * ratio;

                      return Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Tooltip for highlighted day with steps > 0
                            if (day.isHighlighted && day.steps > 0)
                              SizedBox(
                                height: 20,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: _buildTooltip(day.steps, colors),
                                ),
                              )
                            else
                              const SizedBox(height: 20),

                            const SizedBox(height: 4),

                            // Animated bar
                            TweenAnimationBuilder<double>(
                              tween:
                                  Tween<double>(begin: 0.0, end: barHeight),
                              duration: const Duration(milliseconds: 900),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) {
                                return Container(
                                  width: isCompact ? 10 : 12,
                                  height: value,
                                  decoration: BoxDecoration(
                                    color: day.isHighlighted
                                        ? null
                                        : colors.homeWeeklyBarNormal,
                                    gradient: day.isHighlighted
                                        ? colors.homeWeeklyBarHighlight
                                        : null,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 6),

                            // Single-line Day name guaranteed not to wrap
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: SizedBox(
                                height: 15,
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      day.dayName,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: isCompact ? 10 : 11,
                                        fontWeight: day.isHighlighted
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        fontFamily: 'Inter',
                                        color: day.isHighlighted
                                            ? colors.textPrimary
                                            : colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                SizedBox(width: isCompact ? 6 : 10),

                // Vertical Divider
                Container(
                  width: 1.0,
                  height: 98,
                  color: isDark
                      ? const Color(0x28A3E635)
                      : colors.verticalDividerColor,
                ),

                SizedBox(width: isCompact ? 6 : 10),

                // Right metrics: Goal & Best Day with "steps" neatly below each count
                SizedBox(
                  width: isCompact ? 78 : 88,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildRightMetric(
                        icon: Icons.track_changes_rounded,
                        iconColor: isDark
                            ? colors.limeAccent
                            : const Color(0xFF0F766E),
                        label: 'Goal',
                        value: _formatNumber(stats.goal),
                        colors: colors,
                        isCompact: isCompact,
                      ),
                      const SizedBox(height: 12),
                      _buildRightMetric(
                        icon: Icons.emoji_events_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        label: 'Best Day',
                        value: _formatNumber(stats.bestDaySteps),
                        colors: colors,
                        isCompact: isCompact,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightMetric({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required AppColorsExtension colors,
    required bool isCompact,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 16,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: isCompact ? 13 : 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                    height: 1.15,
                  ),
                ),
              ),
              Text(
                'steps',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Inter',
                  color: colors.textSecondary,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTooltip(int steps, AppColorsExtension colors) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: colors.homeTooltipBg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            _formatNumber(steps),
            style: TextStyle(
              color: colors.homeTooltipText,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
            ),
          ),
        ),
        CustomPaint(
          size: const Size(6, 3),
          painter: _TrianglePointerPainter(colors.homeTooltipBg),
        ),
      ],
    );
  }

  static String _formatNumber(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write(',');
    }
    return buffer.toString().split('').reversed.join();
  }
}

class _TrianglePointerPainter extends CustomPainter {
  final Color color;

  _TrianglePointerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
