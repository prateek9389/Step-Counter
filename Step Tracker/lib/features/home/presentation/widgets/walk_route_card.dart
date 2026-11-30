import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/home_models.dart';
import 'route_map_painter.dart';

class WalkRouteCard extends StatelessWidget {
  final DailyStats stats;
  final VoidCallback? onTap;

  const WalkRouteCard({
    super.key,
    required this.stats,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.cardBorder,
            width: colors.cardBorderWidth,
          ),
          boxShadow: isDark ? null : colors.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header row
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 18,
                            color: colors.textPrimary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Your Walk Route',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Outfit',
                                color: colors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // "GPS Tracked" pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.homeGpsPillBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.homeGpsPillText,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'GPS Tracked',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              color: colors.homeGpsPillText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Interactive Map canvas with overlapping stats bar
              InkWell(
                onTap: onTap,
                child: SizedBox(
                  height: 125,
                  child: Stack(
                    children: [
                      // Map background
                      Positioned.fill(
                        child: CustomPaint(
                          painter: RouteMapPainter(
                            backgroundColor: colors.homeMapBg,
                            roadColor: colors.homeMapRoad,
                            parkColor: colors.homeMapPark,
                            routeColor: colors.homeMapRouteGlow,
                            isDark: isDark,
                          ),
                        ),
                      ),

                      // Overlapping bottom metrics bar
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 7,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.homeMapOverlayBarBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colors.homeMapOverlayBarBorder,
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.35 : 0.06,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Distance
                              Expanded(
                                child: _buildMetricItem(
                                  icon: Icons.edit_road_rounded,
                                  value:
                                      '${stats.distanceKm.toStringAsFixed(1)} km',
                                  textColor: colors.textPrimary,
                                  iconColor: colors.textSecondary,
                                ),
                              ),

                              _buildDivider(colors),

                              // Time
                              Expanded(
                                child: _buildMetricItem(
                                  icon: Icons.access_time_rounded,
                                  value: '${stats.activeMinutes} min',
                                  textColor: colors.textPrimary,
                                  iconColor: colors.textSecondary,
                                ),
                              ),

                              _buildDivider(colors),

                              // Calories
                              Expanded(
                                child: _buildMetricItem(
                                  icon: Icons.local_fire_department_rounded,
                                  value: '${stats.calories} kcal',
                                  textColor: colors.textPrimary,
                                  iconColor: colors.textSecondary,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required String value,
    required Color textColor,
    required Color iconColor,
  }) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Outfit',
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(AppColorsExtension colors) {
    return Container(
      width: 1.0,
      height: 14,
      color: colors.verticalDividerColor,
    );
  }
}
