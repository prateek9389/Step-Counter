import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/providers/weekly_analytics_provider.dart';

class AiCoachWeeklyCard extends StatelessWidget {
  final WeeklyAnalyticsState state;

  const AiCoachWeeklyCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;
    final message = _generateCoachMessage();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.challengeDailyCardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.softGreenFill,
              shape: BoxShape.circle,
              border: Border.all(color: colors.cardBorder),
            ),
            child: Icon(Icons.smart_toy_rounded, color: accent, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Coach',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.chevron_right_rounded,
            color: colors.textSecondary,
            size: 24,
          ),
        ],
      ),
    );
  }

  String _generateCoachMessage() {
    if (state.currentWeekStats.isEmpty) {
      return "Start walking this week to get personalized AI insights!";
    }

    String msg = "";

    // Performance summary
    if (state.stepsIncrease > 5) {
      msg +=
          "Excellent work! You walked ${state.stepsIncrease.toStringAsFixed(0)}% more than last week. ";
    } else if (state.stepsIncrease < -5) {
      msg +=
          "You're taking it easy this week. You walked ${state.stepsIncrease.abs().toStringAsFixed(0)}% less than last week. ";
    } else {
      msg +=
          "Great consistency! You're maintaining a steady pace compared to last week. ";
    }

    // Best day
    if (state.bestDay != null) {
      msg +=
          "${DateFormat('EEEE').format(state.bestDay!.date)} was your most active day. ";
    }

    // Suggestion
    if (state.totalSteps < 50000) {
      msg += "Try adding one more evening walk to reach 50,000 steps this week!";
    } else {
      msg += "You're crushing your goals! Keep this momentum up for next week.";
    }

    return msg;
  }
}
