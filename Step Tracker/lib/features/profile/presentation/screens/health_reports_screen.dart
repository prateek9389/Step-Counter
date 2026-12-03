import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../controllers/profile_controller.dart';

/// Weekly Health Reports screen displaying real AI/metric summaries derived from live data.
class HealthReportsScreen extends ConsumerWidget {
  const HealthReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final weeklyStats = ref.watch(weeklyStatsProvider);
    final dailyStats = ref.watch(dailyStatsProvider);
    final goal = ref.watch(dailyStepGoalProvider);

    final totalWeekSteps =
        weeklyStats.weekDays.fold<int>(0, (sum, d) => sum + d.steps);
    final activeDays =
        weeklyStats.weekDays.where((d) => d.steps > 0).length;
    final avgDailySteps =
        activeDays > 0 ? (totalWeekSteps / activeDays).round() : 0;
    final safeGoal = goal > 0 ? goal : 10000;
    final avgGoalPct = ((avgDailySteps / safeGoal) * 100).round();

    final summaryText = totalWeekSteps == 0
        ? 'No steps recorded this week yet. Start walking with GPS tracking or background step counting to generate your personalized weekly health report.'
        : 'This week you logged $totalWeekSteps total steps across $activeDays active day${activeDays == 1 ? '' : 's'}, averaging $avgDailySteps steps/day ($avgGoalPct% of your $safeGoal-step goal). Today: ${dailyStats.formattedSteps} steps, ${dailyStats.distanceKm.toStringAsFixed(1)} km, ${dailyStats.calories} kcal burned.';

    return Scaffold(
      backgroundColor: colors.background,
      body: Container(
        decoration: BoxDecoration(
          color: colors.hasGradientBackground ? null : colors.background,
          gradient: colors.hasGradientBackground
              ? LinearGradient(
                  colors: [colors.background, colors.backgroundGradientEnd],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        child: SafeArea(
          child: FloatingScrollHeaderLayout(
            headerHeight: 68,
            header: const SubPageHeader(
              title: 'Weekly Health Reports',
              subtitle: 'AI summaries & fitness insights',
            ),
            bodyBuilder: (context, topInset) => CustomScrollView(
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: topInset)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  sliver: SliverList.list(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: colors.profileMenuReportsIconHolder,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.insights_rounded,
                                    color: colors.profileMenuReportsAccent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'AI Weekly Summary',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                      fontFamily: 'Outfit',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              summaryText,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: colors.textSecondary,
                                fontFamily: 'Inter',
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
