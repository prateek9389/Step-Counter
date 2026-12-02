import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/providers/weekly_analytics_provider.dart';

class WeeklySummaryGrid extends StatelessWidget {
  final WeeklyAnalyticsState state;

  const WeeklySummaryGrid({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 3 * 12) / 4;

        if (cardWidth < 70) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildCard(
                      colors,
                      isDark,
                      Icons.directions_walk_rounded,
                      accent,
                      colors.softGreenFill,
                      'Total Steps',
                      NumberFormat('#,###').format(state.totalSteps),
                      '',
                      '91% of Goal',
                      true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCard(
                      colors,
                      isDark,
                      Icons.location_on_rounded,
                      colors.homeStatDistanceIcon,
                      colors.profileDiagnosticAgeGenderIconHolder,
                      'Distance',
                      state.totalDistance.toStringAsFixed(1),
                      'km',
                      '${state.distanceIncrease > 0 ? '+' : ''}${state.distanceIncrease.toStringAsFixed(1)}% vs last week',
                      false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildCard(
                      colors,
                      isDark,
                      Icons.local_fire_department_rounded,
                      colors.homeStatCaloriesIcon,
                      colors.statTileStreakTint,
                      'Calories',
                      NumberFormat('#,###').format(state.totalCalories),
                      'kcal',
                      '${state.caloriesIncrease > 0 ? '+' : ''}${state.caloriesIncrease.toStringAsFixed(1)}% vs last week',
                      false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCard(
                      colors,
                      isDark,
                      Icons.timer_outlined,
                      colors.homeStatActiveTimeIcon,
                      colors.softGreenFill,
                      'Active Time',
                      _formatDuration(state.totalActiveMinutes),
                      '',
                      '${state.activeTimeIncrease > 0 ? '+' : ''}${state.activeTimeIncrease.toStringAsFixed(1)}% vs last week',
                      false,
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: _buildCard(
                colors,
                isDark,
                Icons.directions_walk_rounded,
                accent,
                colors.softGreenFill,
                'Total Steps',
                NumberFormat('#,###').format(state.totalSteps),
                '',
                '91% of Goal',
                true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCard(
                colors,
                isDark,
                Icons.location_on_rounded,
                colors.homeStatDistanceIcon,
                colors.profileDiagnosticAgeGenderIconHolder,
                'Distance',
                state.totalDistance.toStringAsFixed(1),
                'km',
                '${state.distanceIncrease > 0 ? '+' : ''}${state.distanceIncrease.toStringAsFixed(1)}% vs last week',
                false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCard(
                colors,
                isDark,
                Icons.local_fire_department_rounded,
                colors.homeStatCaloriesIcon,
                colors.statTileStreakTint,
                'Calories',
                NumberFormat('#,###').format(state.totalCalories),
                'kcal',
                '${state.caloriesIncrease > 0 ? '+' : ''}${state.caloriesIncrease.toStringAsFixed(1)}% vs last week',
                false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCard(
                colors,
                isDark,
                Icons.timer_outlined,
                colors.homeStatActiveTimeIcon,
                colors.softGreenFill,
                'Active Time',
                _formatDuration(state.totalActiveMinutes),
                '',
                '${state.activeTimeIncrease > 0 ? '+' : ''}${state.activeTimeIncrease.toStringAsFixed(1)}% vs last week',
                false,
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDuration(int minutes) {
    final int hours = minutes ~/ 60;
    final int mins = minutes % 60;
    if (hours > 0) return '${hours}h ${mins}m';
    return '${mins}m';
  }

  Widget _buildCard(
    AppColorsExtension colors,
    bool isDark,
    IconData icon,
    Color color,
    Color holderBg,
    String title,
    String value,
    String unit,
    String subtitle,
    bool isSteps,
  ) {
    final trackColor =
        isDark ? colors.homeStepsProgressBarTrack : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.all(14),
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
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: holderBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Inter',
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Inter',
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (isSteps)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: 0.91,
                    backgroundColor: trackColor,
                    valueColor: AlwaysStoppedAnimation(colors.limeAccent),
                    minHeight: 4,
                  ),
                ),
              ],
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'Inter',
                  color: subtitle.contains('+')
                      ? colors.homeStatActiveTimeIcon
                      : colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
