import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/models/walk_session.dart';

class RecentWalksList extends StatelessWidget {
  final List<WalkSession> walks;

  const RecentWalksList({super.key, required this.walks});

  @override
  Widget build(BuildContext context) {
    if (walks.isEmpty) return const SizedBox.shrink();

    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Walks',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Outfit',
                color: colors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'See All',
                style: TextStyle(
                  color: colors.viewAllActionColor,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: walks.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: _buildWalkCard(context, walks[index], colors, isDark),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWalkCard(
    BuildContext context,
    WalkSession walk,
    AppColorsExtension colors,
    bool isDark,
  ) {
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    String title = "Walk";
    if (walk.startTime.hour < 12) {
      title = "Morning Walk";
    } else if (walk.startTime.hour < 17) {
      title = "Afternoon Walk";
    } else {
      title = "Evening Walk";
    }
    if (walk.startTime.weekday == 6 || walk.startTime.weekday == 7) {
      title = "${DateFormat('EEEE').format(walk.startTime)} Walk";
    }

    final durationMins = walk.durationSeconds ~/ 60;

    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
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
            height: 70,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19),
              ),
              gradient: LinearGradient(
                colors: [colors.softGreenFill, colors.homeMapPark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.map_rounded,
                color: accent.withValues(alpha: 0.7),
                size: 30,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, h:mm a').format(walk.startTime),
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMiniStat(
                      Icons.location_on_rounded,
                      colors.homeStatDistanceIcon,
                      '${walk.distanceKm.toStringAsFixed(1)} km',
                      colors,
                    ),
                    _buildMiniStat(
                      Icons.timer_outlined,
                      colors.homeStatActiveTimeIcon,
                      '${durationMins}m',
                      colors,
                    ),
                    _buildMiniStat(
                      Icons.local_fire_department_rounded,
                      colors.homeStatCaloriesIcon,
                      '${walk.calories} kcal',
                      colors,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(
    IconData icon,
    Color color,
    String text,
    AppColorsExtension colors,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
