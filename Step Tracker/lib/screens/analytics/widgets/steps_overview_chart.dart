import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/providers/weekly_analytics_provider.dart';

class StepsOverviewChart extends StatelessWidget {
  final WeeklyAnalyticsState state;
  final int selectedIndex;
  final ValueChanged<int> onDaySelected;

  const StepsOverviewChart({
    super.key,
    required this.state,
    required this.selectedIndex,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    const double goal = 10000;
    final List<BarChartGroupData> barGroups = [];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final List<int> stepsArray = List.filled(7, 0);
    int highestSteps = 0;
    int highestIndex = -1;

    for (final stat in state.currentWeekStats) {
      final int index = stat.date.weekday - 1;
      if (index >= 0 && index < 7) {
        stepsArray[index] = stat.steps;
        if (stat.steps > highestSteps) {
          highestSteps = stat.steps;
          highestIndex = index;
        }
      }
    }

    for (int i = 0; i < 7; i++) {
      final isSelected = i == selectedIndex;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: stepsArray[i].toDouble(),
              width: 22,
              gradient: isSelected
                  ? colors.homeWeeklyBarHighlight
                  : LinearGradient(
                      colors: [
                        colors.homeWeeklyBarNormal,
                        colors.homeWeeklyBarNormal.withValues(alpha: 0.45),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 15000,
                color: Colors.transparent,
              ),
            ),
          ],
          showingTooltipIndicators: stepsArray[i] > 0 ? [0] : [],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Steps Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Steps',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Inter',
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    width: 16,
                    height: 1.5,
                    color: colors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Goal 10,000',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Inter',
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 36),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 16000,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    if (!event.isInterestedForInteractions ||
                        barTouchResponse == null ||
                        barTouchResponse.spot == null) {
                      return;
                    }
                    if (event is FlTapUpEvent) {
                      onDaySelected(barTouchResponse.spot!.touchedBarGroupIndex);
                    }
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => Colors.transparent,
                    tooltipPadding: EdgeInsets.zero,
                    tooltipMargin: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final isHighest = group.x == highestIndex;
                      return BarTooltipItem(
                        isHighest ? '👑\n' : '',
                        const TextStyle(fontSize: 14),
                        children: [
                          TextSpan(
                            text: NumberFormat('#,###').format(rod.toY.toInt()),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              fontSize: 12,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= 7) {
                          return const SizedBox.shrink();
                        }
                        final isSelected = index == selectedIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            days[index],
                            style: TextStyle(
                              color: isSelected
                                  ? accent
                                  : colors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontFamily: 'Inter',
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 5000,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return _buildYAxisLabel('0', colors);
                        if (value == 5000) {
                          return _buildYAxisLabel('5K', colors);
                        }
                        if (value == 10000) {
                          return _buildYAxisLabel('10K', colors);
                        }
                        if (value == 15000) {
                          return _buildYAxisLabel('15K', colors);
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5000,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: colors.cardBorder,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goal,
                      color: colors.textMuted,
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYAxisLabel(String text, AppColorsExtension colors) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: colors.textSecondary,
          fontFamily: 'Inter',
          fontSize: 12,
        ),
      ),
    );
  }
}
