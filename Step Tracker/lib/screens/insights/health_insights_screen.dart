import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../providers/stats_provider.dart';
import '../../providers/walk_provider.dart';

class HealthInsightsScreen extends ConsumerWidget {
  const HealthInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final allStatsAsync = ref.watch(allDailyStatsStreamProvider);
    final walkHistoryAsync = ref.watch(walkHistoryStreamProvider);

    final allStats = allStatsAsync.value ?? [];
    final walkHistory = walkHistoryAsync.value ?? [];

    // ── Compute real stats from last 7 days ─────────────────────────────────
    final now = DateTime.now();
    final last7 = allStats.where((s) {
      return now.difference(s.date).inDays < 7;
    }).toList();

    final last14 = allStats.where((s) {
      final diff = now.difference(s.date).inDays;
      return diff >= 7 && diff < 14;
    }).toList();

    final int totalStepsThis = last7.fold(0, (a, b) => a + b.steps);
    final int totalStepsPrev = last14.fold(0, (a, b) => a + b.steps);
    final int totalCalThis = last7.fold(0, (a, b) => a + b.calories);

    final double avgDailySteps = last7.isEmpty ? 0 : totalStepsThis / last7.length;

    // Walking trend: percent change vs previous 7 days
    final double trendPct = totalStepsPrev == 0
        ? 0
        : ((totalStepsThis - totalStepsPrev) / totalStepsPrev) * 100;
    final bool trendPositive = trendPct >= 0;
    final String trendLabel = trendPositive
        ? '+${trendPct.toStringAsFixed(1)}% distance'
        : '${trendPct.toStringAsFixed(1)}% distance';

    // Best walk time — most common start hour from walk sessions this week
    String bestWalkTime = 'N/A';
    if (walkHistory.isNotEmpty) {
      final recentWalks = walkHistory.where((w) {
        return now.difference(w.startTime).inDays < 7;
      }).toList();
      if (recentWalks.isNotEmpty) {
        final Map<int, int> hourCounts = {};
        for (final w in recentWalks) {
          hourCounts[w.startTime.hour] = (hourCounts[w.startTime.hour] ?? 0) + 1;
        }
        final bestHour = hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
        final dt = DateTime(2000, 1, 1, bestHour);
        bestWalkTime = DateFormat('h:mm a').format(dt);
      }
    }

    // Trend status label
    String statusLabel;
    Color statusColor;
    if (last7.isEmpty) {
      statusLabel = 'NO DATA';
      statusColor = Colors.grey;
    } else if (trendPct > 5) {
      statusLabel = 'IMPROVING';
      statusColor = AppColors.success;
    } else if (trendPct >= -5) {
      statusLabel = 'STEADY';
      statusColor = AppColors.primary;
    } else {
      statusLabel = 'DECLINING';
      statusColor = AppColors.danger;
    }

    // Narrative summary
    String summaryText;
    if (last7.isEmpty) {
      summaryText = 'Start logging your walks to get personalized AI health insights. Tap the Walk tab and record your first session!';
    } else {
      final cadenceChange = trendPct.abs().toStringAsFixed(1);
      if (trendPositive) {
        summaryText = 'Your walking activity increased by $cadenceChange% compared to last week! Excellent work maintaining a consistent cardiovascular workload.';
      } else {
        summaryText = 'Your walking activity decreased by $cadenceChange% compared to last week. Try to add one more short walk each day to get back on track!';
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        border: Border.all(
          color: isDark ? const Color(0x1AFFFFFF) : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Header drawer grabber
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Title Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.analytics_rounded, color: AppColors.secondary, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'AI Health Insights',
                      style: theme.textTheme.displaySmall?.copyWith(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 24),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),

          Expanded(
            child: (allStatsAsync.isLoading || walkHistoryAsync.isLoading)
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Weekly report card
                        GlassCard(
                          borderColor: AppColors.secondary.withOpacity(0.3),
                          gradient: LinearGradient(
                            colors: isDark ? [const Color(0xFF0B1D28), const Color(0xFF0B1220)] : [Colors.white, const Color(0xFFE0F7FF)],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('WEEKLY HEALTH STATUS', style: TextStyle(color: AppColors.secondary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                                    child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                summaryText,
                                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Real stats grid
                        Text('Summary Analytics', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDiagnosticTile(
                                'Avg Daily Steps',
                                avgDailySteps > 0 ? '${avgDailySteps.round()} Steps' : 'No data',
                                Icons.directions_walk_rounded,
                                AppColors.primary,
                                isDark,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildDiagnosticTile(
                                'Best Walk Time',
                                bestWalkTime,
                                Icons.schedule_rounded,
                                AppColors.secondary,
                                isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDiagnosticTile(
                                'Calories (7 days)',
                                totalCalThis > 0 ? '$totalCalThis kcal' : 'No data',
                                Icons.local_fire_department_rounded,
                                AppColors.danger,
                                isDark,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildDiagnosticTile(
                                'Walking Trend',
                                last7.isEmpty ? 'No data' : trendLabel,
                                trendPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                trendPositive ? AppColors.success : AppColors.danger,
                                isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // AI suggestions list
                        Text('StrideAI Suggestions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        _buildSuggestionItem(
                          icon: Icons.lightbulb_rounded,
                          title: 'Post-Meal Walking Benefit',
                          desc: 'A brief 10-minute walk after lunch can help lower blood glucose levels by up to 22% compared to static rest.',
                          color: AppColors.warning,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),
                        _buildSuggestionItem(
                          icon: Icons.directions_run_rounded,
                          title: 'Cadence Suggestion',
                          desc: 'To improve aerobic base, try to maintain a step frequency of 100–110 steps/min. Use Running mode for interval reminders.',
                          color: AppColors.secondary,
                          isDark: isDark,
                        ),
                        if (!trendPositive && last7.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _buildSuggestionItem(
                            icon: Icons.flag_rounded,
                            title: 'Boost Your Streak',
                            desc: 'Your activity dropped compared to last week. Try setting a smaller daily goal first — consistency matters more than distance!',
                            color: AppColors.danger,
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticTile(String label, String value, IconData icon, Color color, bool isDark) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : AppColors.textLight)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSuggestionItem({
    required IconData icon,
    required String title,
    required String desc,
    required Color color,
    required bool isDark,
  }) {
    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isDark ? Colors.white : AppColors.textLight)),
                const SizedBox(height: 6),
                Text(desc, style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
