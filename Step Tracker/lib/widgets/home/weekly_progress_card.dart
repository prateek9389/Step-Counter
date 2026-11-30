import 'package:flutter/material.dart';
import '../../models/mock_fitness_data.dart';
import '../../theme/step_tracker_theme.dart';

/// 7. Weekly Progress Card with 7 vertical bars, Thursday tooltip, and Goal/Best Day sidebar
class WeeklyProgressCard extends StatelessWidget {
  final List<WeeklyBarDay> days;
  final int goalSteps;
  final int bestDaySteps;
  final VoidCallback? onViewMoreTap;

  const WeeklyProgressCard({
    super.key,
    this.days = const [
      WeeklyBarDay(dayLabel: 'Mon', steps: 4200),
      WeeklyBarDay(dayLabel: 'Tue', steps: 5600),
      WeeklyBarDay(dayLabel: 'Wed', steps: 7100),
      WeeklyBarDay(dayLabel: 'Thu', steps: 10248, isHighlighted: true),
      WeeklyBarDay(dayLabel: 'Fri', steps: 4800),
      WeeklyBarDay(dayLabel: 'Sat', steps: 6900),
      WeeklyBarDay(dayLabel: 'Sun', steps: 8400),
    ],
    this.goalSteps = 10000,
    this.bestDaySteps = 12346,
    this.onViewMoreTap,
  });

  String _formatNumber(int n) {
    return n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onViewMoreTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? StepTrackerColors.darkCardSurface : StepTrackerColors.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: isDark
                  ? Border.all(color: StepTrackerColors.darkCardBorder, width: 1.0)
                  : null,
              boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Icon + Title + View More Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bar_chart_rounded,
                              color: isDark ? StepTrackerColors.limeAccent : StepTrackerColors.primaryTeal,
                              size: 20,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Weekly Progress',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onViewMoreTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View More',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? StepTrackerColors.limeAccent : const Color(0xFF0284C7),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: isDark ? StepTrackerColors.limeAccent : const Color(0xFF0284C7),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Chart & Sidebar Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left: 7 Rounded Bars (Flex 6)
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 125,
                        child: CustomPaint(
                          painter: _WeeklyBarChartCustomPainter(
                            days: days,
                            maxSteps: 12000,
                            isDark: isDark,
                          ),
                        ),
                      ),
                    ),

                    // Vertical Divider
                    Container(
                      width: 1,
                      height: 90,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: isDark ? const Color(0xFF1E2C23) : const Color(0xFFE2E8F0),
                    ),

                    // Right: Goal + Best Day Sidebar (Flex 4)
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildWeeklyStat(
                            icon: Icons.gps_fixed_rounded,
                            iconColor: isDark ? StepTrackerColors.limeAccent : const Color(0xFF00B4D8),
                            bgColor: isDark ? const Color(0xFF10261D) : const Color(0xFFE0F7FA),
                            label: 'Goal',
                            value: '${_formatNumber(goalSteps)} steps',
                            isDark: isDark,
                          ),
                          const SizedBox(height: 14),
                          _buildWeeklyStat(
                            icon: Icons.emoji_events_rounded,
                            iconColor: StepTrackerColors.goldTrophy,
                            bgColor: isDark ? const Color(0xFF262112) : StepTrackerColors.goldLight,
                            label: 'Best Day',
                            value: '${_formatNumber(bestDaySteps)} steps',
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyStat({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? StepTrackerColors.darkTextSecondary : StepTrackerColors.textSecondary,
                ),
              ),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Custom painter for the 7 bars and the exact Thursday tooltip bubble
class _WeeklyBarChartCustomPainter extends CustomPainter {
  final List<WeeklyBarDay> days;
  final int maxSteps;
  final bool isDark;

  const _WeeklyBarChartCustomPainter({
    required this.days,
    required this.maxSteps,
    this.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const labelHeight = 18.0;
    const tooltipHeight = 22.0;
    final chartHeight = h - labelHeight - tooltipHeight;
    final barWidth = (w / days.length) * 0.45;
    final barSlotWidth = w / days.length;

    for (int i = 0; i < days.length; i++) {
      final day = days[i];
      final centerX = (i * barSlotWidth) + (barSlotWidth / 2);
      final barLeft = centerX - (barWidth / 2);

      // 1. Background Track Bar
      final trackPaint = Paint()
        ..color = isDark ? const Color(0xFF14241B) : const Color(0xFFF1F5F9)
        ..style = PaintingStyle.fill;
      final trackRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(barLeft, tooltipHeight, barWidth, chartHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(trackRRect, trackPaint);

      // 2. Active Step Bar Fill (Vibrant lime gradient/tones in Dark Mode)
      final barHeight = (day.steps / maxSteps).clamp(0.0, 1.0) * chartHeight;
      final barTop = tooltipHeight + chartHeight - barHeight;

      final fillPaint = Paint()..style = PaintingStyle.fill;
      if (isDark) {
        fillPaint.color = day.isHighlighted
            ? StepTrackerColors.limeAccent
            : const Color(0xFF4ADE80).withValues(alpha: 0.65);
      } else {
        if (day.isHighlighted) {
          fillPaint.color = const Color(0xFF0088CC);
        } else {
          fillPaint.color = const Color(0xFF99E6D8);
        }
      }

      final barRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(barLeft, barTop, barWidth, barHeight),
        const Radius.circular(6),
      );
      canvas.drawRRect(barRRect, fillPaint);

      // 3. Highlighted Tooltip Bubble with arrow
      if (day.isHighlighted) {
        final bubbleWidth = 46.0;
        final bubbleHeight = 17.0;
        final bubbleLeft = centerX - (bubbleWidth / 2);
        final bubbleTop = 0.0;

        // Tooltip bubble body
        final bubblePaint = Paint()
          ..color = isDark ? StepTrackerColors.limeAccent : const Color(0xFF0088CC)
          ..style = PaintingStyle.fill;

        final bubbleRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bubbleLeft, bubbleTop, bubbleWidth, bubbleHeight),
          const Radius.circular(7),
        );
        canvas.drawRRect(bubbleRRect, bubblePaint);

        // Tooltip downward triangle arrow
        final arrowPath = Path()
          ..moveTo(centerX - 3.5, bubbleHeight)
          ..lineTo(centerX + 3.5, bubbleHeight)
          ..lineTo(centerX, bubbleHeight + 3.5)
          ..close();
        canvas.drawPath(arrowPath, bubblePaint);

        // Tooltip text
        final textPainter = TextPainter(
          text: TextSpan(
            text: '10,248',
            style: TextStyle(
              color: isDark ? const Color(0xFF0A1C12) : Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(
          canvas,
          Offset(centerX - (textPainter.width / 2), (bubbleHeight - textPainter.height) / 2),
        );
      }

      // 4. Day label below bar
      final labelStyle = TextStyle(
        color: isDark
            ? (day.isHighlighted ? StepTrackerColors.limeAccent : StepTrackerColors.darkTextSecondary)
            : (day.isHighlighted ? const Color(0xFF0284C7) : StepTrackerColors.textSecondary),
        fontSize: 10,
        fontWeight: day.isHighlighted ? FontWeight.bold : FontWeight.normal,
      );

      final labelPainter = TextPainter(
        text: TextSpan(text: day.dayLabel, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(
        canvas,
        Offset(centerX - (labelPainter.width / 2), h - labelHeight + 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarChartCustomPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.days != days;
}
