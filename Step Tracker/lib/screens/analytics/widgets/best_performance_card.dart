import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/providers/weekly_analytics_provider.dart';

class BestPerformanceCard extends StatelessWidget {
  final WeeklyAnalyticsState state;

  const BestPerformanceCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    // Derived stats
    final bestDay = state.bestDay;
    final bestDayName =
        bestDay != null ? DateFormat('EEEE').format(bestDay.date) : '--';
    final bestDaySteps =
        bestDay != null ? NumberFormat('#,###').format(bestDay.steps) : '0';

    final longestWalk = state.longestWalk;
    final longestWalkKm =
        longestWalk != null ? longestWalk.distanceKm.toStringAsFixed(1) : '0.0';
    final longestWalkDay = longestWalk != null
        ? DateFormat('EEEE').format(longestWalk.startTime)
        : '--';

    final highestCalDay = state.highestCaloriesDay;
    final highestCalVal = highestCalDay != null
        ? NumberFormat('#,###').format(highestCalDay.calories)
        : '0';
    final highestCalName = highestCalDay != null
        ? DateFormat('EEEE').format(highestCalDay.date)
        : '--';

    // Compute fastest pace walk
    double fastestPace = 9999.0;
    String fastestPaceDay = '--';
    for (final walk in state.currentWeekWalks) {
      if (walk.distanceKm > 0.5) {
        final pace = (walk.durationSeconds / 60) / walk.distanceKm;
        if (pace < fastestPace) {
          fastestPace = pace;
          fastestPaceDay = DateFormat('EEEE').format(walk.startTime);
        }
      }
    }
    final fastestPaceStr = fastestPace < 9999.0
        ? '${fastestPace.toInt()}:${((fastestPace - fastestPace.toInt()) * 60).toInt().toString().padLeft(2, '0')}'
        : '--';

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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.statTileBadgesTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: colors.coinGold,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Best Performance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 300) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildItem(
                            'Best Day',
                            bestDayName,
                            '$bestDaySteps steps',
                            colors,
                            accent,
                          ),
                        ),
                        Expanded(
                          child: _buildItem(
                            'Longest Walk',
                            '$longestWalkKm km',
                            longestWalkDay,
                            colors,
                            colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildItem(
                            'Most Calories',
                            '$highestCalVal kcal',
                            highestCalName,
                            colors,
                            colors.textSecondary,
                          ),
                        ),
                        Expanded(
                          child: _buildItem(
                            'Fastest Pace',
                            '$fastestPaceStr min/km',
                            fastestPaceDay,
                            colors,
                            colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildItem(
                      'Best Day',
                      bestDayName,
                      '$bestDaySteps steps',
                      colors,
                      accent,
                    ),
                  ),
                  _buildDivider(colors),
                  Expanded(
                    child: _buildItem(
                      'Longest Walk',
                      '$longestWalkKm km',
                      longestWalkDay,
                      colors,
                      colors.textSecondary,
                    ),
                  ),
                  _buildDivider(colors),
                  Expanded(
                    child: _buildItem(
                      'Most Calories',
                      '$highestCalVal kcal',
                      highestCalName,
                      colors,
                      colors.textSecondary,
                    ),
                  ),
                  _buildDivider(colors),
                  Expanded(
                    child: _buildItem(
                      'Fastest Pace',
                      '$fastestPaceStr min/km',
                      fastestPaceDay,
                      colors,
                      colors.textSecondary,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(AppColorsExtension colors) {
    return Container(
      width: 1,
      height: 40,
      color: colors.verticalDividerColor,
      margin: const EdgeInsets.symmetric(horizontal: 12),
    );
  }

  Widget _buildItem(
    String title,
    String value,
    String subtitle,
    AppColorsExtension colors,
    Color subtitleColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'Inter',
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: colors.textPrimary,
                fontFamily: 'Outfit',
              ),
              children: [
                TextSpan(text: value.split(' ')[0]),
                if (value.contains(' ')) ...[
                  TextSpan(
                    text: ' ${value.split(' ')[1]}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
              color: subtitleColor,
            ),
          ),
        ),
      ],
    );
  }
}
