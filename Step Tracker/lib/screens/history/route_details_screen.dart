import 'package:flutter/material.dart';
import '../../core/theme/app_colors_extension.dart';
import '../../models/walk_session.dart';
import '../../widgets/common/floating_page_header.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/live_map_card.dart';

class RouteDetailsScreen extends StatelessWidget {
  final WalkSession activity;

  const RouteDetailsScreen({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return Scaffold(
      backgroundColor: colors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
            header: SubPageHeader(
              title: 'Workout Detail',
              subtitle: activity.startTime.toString().substring(0, 16),
              trailing: HeaderCircleButton(
                icon: Icons.download_rounded,
                backgroundColor: colors.homeHeaderBtnBg,
                iconColor: colors.homeHeaderBtnIcon,
                borderColor: colors.homeHeaderBtnBorder,
                tooltip: 'Export GPX',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('GPX file exported to Downloads.'),
                      backgroundColor: accent,
                    ),
                  );
                },
              ),
            ),
            bodyBuilder: (context, topInset) => CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: topInset)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Large Map Path Card
                      LiveMapCard(
                        points: activity.route,
                        height: 240,
                        interactive: true,
                      ),
                      const SizedBox(height: 20),

                      // Title + Date Row
                      Text(
                        'Walk Session',
                        style: TextStyle(
                          fontSize: 24,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.wb_sunny_outlined,
                            size: 15,
                            color: colors.homeStatCaloriesIcon,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            activity.startTime.toString().substring(0, 16),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontFamily: 'Inter',
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Detailed metrics Grid
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: colors.cardBackground,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: colors.cardBorder,
                            width: colors.cardBorderWidth,
                          ),
                          boxShadow: isDark ? null : colors.cardShadow,
                        ),
                        child: GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.5,
                          children: [
                            _buildMetricTile(
                              colors,
                              'Distance Covered',
                              '${activity.distanceKm} km',
                              colors.homeStatDistanceIcon,
                            ),
                            _buildMetricTile(
                              colors,
                              'Duration',
                              activity.durationString,
                              colors.homeStatActiveTimeIcon,
                            ),
                            _buildMetricTile(
                              colors,
                              'Steps Count',
                              '${activity.steps}',
                              accent,
                            ),
                            _buildMetricTile(
                              colors,
                              'Calories Burned',
                              '${activity.calories} kcal',
                              colors.homeStatCaloriesIcon,
                            ),
                            _buildMetricTile(
                              colors,
                              'Average Speed',
                              '${activity.avgSpeedKmH} km/h',
                              colors.homeStatDistanceIcon,
                            ),
                            _buildMetricTile(
                              colors,
                              'Maximum Speed',
                              '${activity.maxSpeedKmH} km/h',
                              colors.homeStatCaloriesIcon,
                            ),
                            _buildMetricTile(
                              colors,
                              'Average Pace',
                              '${activity.paceString} /km',
                              colors.homeStatActiveTimeIcon,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Export Button
                      CustomButton(
                        text: 'Export GPS Route (.gpx)',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'GPX file exported to Downloads.',
                              ),
                              backgroundColor: accent,
                            ),
                          );
                        },
                        type: ButtonType.primary,
                        icon: Icon(
                          Icons.share_location_rounded,
                          color: isDark ? const Color(0xFF07130D) : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTile(
    AppColorsExtension colors,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 4,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
