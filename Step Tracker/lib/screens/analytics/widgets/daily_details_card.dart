import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/features/profile/presentation/controllers/profile_controller.dart';
import 'package:stride_ai/models/daily_stat.dart';
import 'package:stride_ai/providers/weekly_analytics_provider.dart';

class DailyDetailsCard extends ConsumerWidget {
  final WeeklyAnalyticsState state;
  final int selectedIndex;

  const DailyDetailsCard({
    super.key,
    required this.state,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(dailyStepGoalProvider);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    DailyStat? stat;
    for (final s in state.currentWeekStats) {
      if (s.date.weekday - 1 == selectedIndex) {
        stat = s;
        break;
      }
    }

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final date = stat?.date ?? startOfWeek.add(Duration(days: selectedIndex));

    final steps = stat?.steps ?? 0;
    final distance = stat?.distanceKm ?? 0.0;
    final calories = stat?.calories ?? 0;
    final activeMins = stat?.activeMinutes ?? 0;

    final paceStr = distance > 0 && activeMins > 0
        ? '${activeMins ~/ distance}:${((activeMins / distance - (activeMins ~/ distance)) * 60).toInt().toString().padLeft(2, '0')}'
        : '0:00';
    final speedStr = activeMins > 0
        ? (distance / (activeMins / 60.0)).toStringAsFixed(1)
        : '0.0';
    final goalCompleted = steps >= (goal > 0 ? goal : 10000);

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
            'Daily Details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.periodSelectedBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('E').format(date).toUpperCase(),
                      style: TextStyle(
                        color:
                            colors.periodSelectedText.withValues(alpha: 0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                      ),
                    ),
                    Text(
                      DateFormat('d').format(date),
                      style: TextStyle(
                        color: colors.periodSelectedText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE').format(date),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      DateFormat('d MMM yyyy').format(date),
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Inter',
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: colors.textSecondary),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
            ],
          ),
          const SizedBox(height: 20),
          _buildDetailRow(
            colors,
            Icons.directions_walk_rounded,
            accent,
            'Steps',
            NumberFormat('#,###').format(steps),
            '',
          ),
          _buildDetailRow(
            colors,
            Icons.location_on_rounded,
            colors.homeStatDistanceIcon,
            'Distance',
            distance.toStringAsFixed(1),
            'km',
          ),
          _buildDetailRow(
            colors,
            Icons.local_fire_department_rounded,
            colors.homeStatCaloriesIcon,
            'Calories',
            NumberFormat('#,###').format(calories),
            'kcal',
          ),
          _buildDetailRow(
            colors,
            Icons.timer_outlined,
            colors.homeStatActiveTimeIcon,
            'Active Time',
            _formatDuration(activeMins),
            '',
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
            speedStr,
            'km/h',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: colors.homeStatActiveTimeIcon,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Goal',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 13,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    goalCompleted
                        ? Icons.check_circle_rounded
                        : Icons.pending_actions_rounded,
                    color: goalCompleted
                        ? colors.homeStatActiveTimeIcon
                        : colors.coinGold,
                    size: 15,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    goalCompleted ? 'Completed' : 'Pending',
                    style: TextStyle(
                      color: goalCompleted
                          ? colors.homeStatActiveTimeIcon
                          : colors.coinGold,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration(int minutes) {
    final int hours = minutes ~/ 60;
    final int mins = minutes % 60;
    if (hours > 0) return '${hours}h ${mins}m';
    return '${mins}m';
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
