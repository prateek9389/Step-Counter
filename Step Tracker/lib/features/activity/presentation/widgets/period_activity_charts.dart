import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/activity_entry.dart';

/// Shared KPI highlight strip displayed in Month and Year Activity views.
class PeriodKpiStrip extends StatelessWidget {
  final List<({String label, String value, String? hint, IconData icon})> items;

  const PeriodKpiStrip({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: colors.cardBorder,
                    width: colors.cardBorderWidth,
                  ),
                  boxShadow: colors.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          items[i].icon,
                          size: 14,
                          color: isDark
                              ? colors.limeAccent
                              : colors.primaryDarkGreenStart,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              items[i].label,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        items[i].value,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ),
                    if (items[i].hint != null) ...[
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          items[i].hint!,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10,
                            color: colors.textMuted,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable vertical bar chart card used by both Day (hourly buckets)
/// and Year (12-month bars) views.
class PeriodBarChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<PeriodBarEntry> entries;
  final ValueChanged<int>? onBarTap;
  final double barWidth;
  final String emptyHint;

  const PeriodBarChartCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.entries,
    this.onBarTap,
    this.barWidth = 14,
    this.emptyHint = 'No step data recorded yet for this period',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxSteps = entries.isEmpty
        ? 0
        : entries.map((e) => e.steps).reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
          boxShadow: colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 18,
                  color: isDark ? colors.limeAccent : colors.primaryDarkGreenStart,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (subtitle != null)
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 122,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(entries.length, (idx) {
                  final entry = entries[idx];
                  final ratio = maxSteps > 0 && entry.steps > 0
                      ? (entry.steps / maxSteps).clamp(0.16, 1.0)
                      : 0.10;
                  final barHeight = 72.0 * ratio;

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onBarTap != null ? () => onBarTap!(idx) : null,
                      child: Tooltip(
                        message:
                            '${entry.fullLabel}: ${NumberFormat('#,###').format(entry.steps)} steps',
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (entry.isHighlighted && entry.steps > 0)
                              SizedBox(
                                height: 18,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.homeTooltipBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      NumberFormat.compact().format(entry.steps),
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: colors.homeTooltipText,
                                        fontFamily: 'Outfit',
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else
                              const SizedBox(height: 18),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              width: barWidth,
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: entry.steps == 0
                                    ? colors.softGreenFill
                                    : (entry.isHighlighted
                                        ? null
                                        : colors.homeWeeklyBarNormal),
                                gradient: entry.steps > 0 && entry.isHighlighted
                                    ? colors.homeWeeklyBarHighlight
                                    : null,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: SizedBox(
                                height: 15,
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      entry.label,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: entry.isHighlighted
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        color: entry.isHighlighted
                                            ? colors.textPrimary
                                            : colors.textSecondary,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            if (maxSteps == 0) ...[
              const SizedBox(height: 8),
              Text(
                emptyHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: colors.textMuted,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Interactive Mon-Sun calendar heatmap card for the Month Activity page.
class MonthCalendarCard extends StatelessWidget {
  final MonthSummary summary;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDaySelected;

  const MonthCalendarCard({
    super.key,
    required this.summary,
    required this.selectedDate,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final leadingEmpty = summary.monthStart.weekday - 1; // Mon=0 .. Sun=6
    final totalCells = leadingEmpty + summary.calendarDays.length;
    final rowCount = (totalCells / 7).ceil();
    const weekdayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
          boxShadow: colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Monthly Calendar',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ),
                if (selectedDate != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => onDaySelected(selectedDate!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.softGreenFill,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Show all',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.circleButtonIcon,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: weekdayHeaders
                  .map(
                    (h) => Expanded(
                      child: Center(
                        child: Text(
                          h,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.textMuted,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            for (int r = 0; r < rowCount; r++) ...[
              Row(
                children: [
                  for (int c = 0; c < 7; c++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: _buildCell(
                          context: context,
                          colors: colors,
                          cellIndex: r * 7 + c - leadingEmpty,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 4,
                children: [
                  _legendItem(
                    colors.dayChipSelectedBg,
                    'Goal / Selected',
                    colors,
                  ),
                  _legendItem(colors.dayChipCompletedBg, 'Active', colors),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCell({
    required BuildContext context,
    required AppColorsExtension colors,
    required int cellIndex,
  }) {
    if (cellIndex < 0 || cellIndex >= summary.calendarDays.length) {
      return const SizedBox(height: 34);
    }

    final cell = summary.calendarDays[cellIndex];
    final isSelected = selectedDate != null &&
        selectedDate!.year == cell.date.year &&
        selectedDate!.month == cell.date.month &&
        selectedDate!.day == cell.date.day;

    final Color bg;
    final Color textColor;
    final BoxBorder? border;

    if (isSelected) {
      bg = colors.dayChipSelectedBg;
      textColor = colors.dayChipSelectedText;
      border = null;
    } else if (cell.goalReached) {
      bg = colors.dayChipSelectedBg.withValues(alpha: 0.78);
      textColor = colors.dayChipSelectedText;
      border = null;
    } else if (cell.hasActivity) {
      bg = colors.dayChipCompletedBg;
      textColor = colors.dayChipCompletedText;
      border = null;
    } else {
      bg = Colors.transparent;
      textColor = cell.isFuture ? colors.textMuted : colors.textSecondary;
      border = Border.all(
        color: colors.dayChipUpcomingBorder.withValues(alpha: 0.7),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onDaySelected(cell.date),
      child: Tooltip(
        message:
            '${DateFormat('MMM d').format(cell.date)}: ${NumberFormat('#,###').format(cell.steps)} steps',
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: border,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${cell.dayNumber}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: (isSelected || cell.hasActivity)
                      ? FontWeight.bold
                      : FontWeight.w500,
                  color: textColor,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label, AppColorsExtension colors) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: colors.textSecondary,
            fontFamily: 'Inter',
          ),
        ),
      ],
    );
  }
}
