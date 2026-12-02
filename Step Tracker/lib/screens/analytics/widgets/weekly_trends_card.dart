import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/providers/weekly_analytics_provider.dart';

class WeeklyTrendsCard extends StatelessWidget {
  final WeeklyAnalyticsState state;

  const WeeklyTrendsCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildAveragesCard(context),
        const SizedBox(height: 16),
        _buildComparisonCard(context),
      ],
    );
  }

  Widget _buildAveragesCard(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    final paceStr = state.avgDistance > 0
        ? '${state.avgPace.toInt()}:${((state.avgPace - state.avgPace.toInt()) * 60).toInt().toString().padLeft(2, '0')}'
        : '0:00';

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
          Text(
            'Weekly Trends',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            colors,
            Icons.directions_walk_rounded,
            accent,
            'Avg. Steps',
            NumberFormat('#,###').format(state.avgSteps),
            '',
          ),
          _buildDetailRow(
            colors,
            Icons.location_on_rounded,
            colors.homeStatDistanceIcon,
            'Avg. Distance',
            state.avgDistance.toStringAsFixed(1),
            'km',
          ),
          _buildDetailRow(
            colors,
            Icons.local_fire_department_rounded,
            colors.homeStatCaloriesIcon,
            'Avg. Calories',
            NumberFormat('#,###').format(state.avgCalories),
            'kcal',
          ),
          _buildDetailRow(
            colors,
            Icons.speed_rounded,
            accent,
            'Avg. Pace',
            paceStr,
            'min/km',
          ),
          _buildDetailRow(
            colors,
            Icons.speed_rounded,
            accent,
            'Avg. Speed',
            state.avgSpeed.toStringAsFixed(1),
            'km/h',
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    int maxSteps = 0;
    for (final stat in state.currentWeekStats) {
      if (stat.steps > maxSteps) maxSteps = stat.steps;
    }
    for (final stat in state.previousWeekStats) {
      if (stat.steps > maxSteps) maxSteps = stat.steps;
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
          Text(
            'This Week vs Last Week',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This Week',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Inter',
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    NumberFormat('#,###').format(state.totalSteps),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                      color: accent,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    state.stepsIncrease >= 0
                        ? Icons.arrow_drop_up_rounded
                        : Icons.arrow_drop_down_rounded,
                    color: state.stepsIncrease >= 0
                        ? colors.homeStatActiveTimeIcon
                        : const Color(0xFFEF4444),
                    size: 24,
                  ),
                  Text(
                    '${state.stepsIncrease.abs().toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                      color: state.stepsIncrease >= 0
                          ? colors.homeStatActiveTimeIcon
                          : const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Last Week',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Inter',
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    NumberFormat('#,###').format(state.prevTotalSteps),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 60,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: maxSteps > 0 ? maxSteps * 1.2 : 10,
                lineBarsData: [
                  LineChartBarData(
                    spots: _getSpots(state.previousWeekStats),
                    isCurved: true,
                    color: colors.textMuted.withValues(alpha: 0.35),
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: _getSpots(state.currentWeekStats),
                    isCurved: true,
                    color: accent,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: colors.cardBackground,
                          strokeWidth: 1.8,
                          strokeColor: accent,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          accent.withValues(alpha: 0.25),
                          accent.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _getSpots(List<dynamic> stats) {
    final List<FlSpot> spots = [];
    final List<int> stepsArray = List.filled(7, 0);
    for (final stat in stats) {
      final int index = stat.date.weekday - 1;
      if (index >= 0 && index < 7) {
        stepsArray[index] = stat.steps;
      }
    }
    for (int i = 0; i < 7; i++) {
      spots.add(FlSpot(i.toDouble(), stepsArray[i].toDouble()));
    }
    return spots;
  }

  Widget _buildDetailRow(
    AppColorsExtension colors,
    IconData icon,
    Color color,
    String label,
    String value,
    String unit,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 13,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
