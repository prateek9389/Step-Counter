import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../providers/walk_provider.dart';
import '../../../../widgets/live_map_card.dart';
import '../../domain/models/home_models.dart';

class WalkRouteCard extends ConsumerWidget {
  final DailyStats stats;
  final VoidCallback? onTap;

  const WalkRouteCard({
    super.key,
    required this.stats,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    List<GeoPoint> routePoints = const [];
    double routeDistanceKm = stats.distanceKm;
    int routeMinutes = stats.activeMinutes;
    int routeCalories = stats.calories;
    try {
      final activeWalk = ref.watch(activeWalkStreamProvider).value;
      if (activeWalk != null && activeWalk.route.isNotEmpty) {
        routePoints = activeWalk.route;
        routeDistanceKm = activeWalk.distanceKm;
        routeMinutes = activeWalk.durationSeconds ~/ 60;
        routeCalories = activeWalk.calories;
      } else {
        final history = ref.watch(walkHistoryStreamProvider).value;
        if (history != null && history.isNotEmpty) {
          for (final w in history) {
            if (w.route.isNotEmpty) {
              routePoints = w.route;
              routeDistanceKm = w.distanceKm;
              routeMinutes = w.durationSeconds ~/ 60;
              routeCalories = w.calories;
              break;
            }
          }
        }
      }
    } catch (_) {
      // Safe fallback in test/offline mode
    }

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
          borderRadius: BorderRadius.circular(23),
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

                    // "GPS Tracked" / "No Route Yet" pill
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
                              color: routePoints.isNotEmpty
                                  ? colors.homeGpsPillText
                                  : colors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            routePoints.isNotEmpty
                                ? 'GPS Tracked'
                                : 'No Route Yet',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              color: routePoints.isNotEmpty
                                  ? colors.homeGpsPillText
                                  : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Real LiveMapCard embedded with overlapping bottom stats strip
              SizedBox(
                height: 155,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LiveMapCard(
                        points: routePoints,
                        height: 155,
                        interactive: false,
                        embedded: true,
                        showStatusPill: false,
                        onTap: onTap,
                      ),
                    ),

                    // Overlapping bottom metrics bar
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: GestureDetector(
                        onTap: onTap,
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
                                  alpha: isDark ? 0.35 : 0.08,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildMetricItem(
                                  icon: Icons.edit_road_rounded,
                                  value:
                                      '${routeDistanceKm.toStringAsFixed(1)} km',
                                  textColor: colors.textPrimary,
                                  iconColor: colors.textSecondary,
                                ),
                              ),
                              _buildDivider(colors),
                              Expanded(
                                child: _buildMetricItem(
                                  icon: Icons.access_time_rounded,
                                  value: '$routeMinutes min',
                                  textColor: colors.textPrimary,
                                  iconColor: colors.textSecondary,
                                ),
                              ),
                              _buildDivider(colors),
                              Expanded(
                                child: _buildMetricItem(
                                  icon: Icons.local_fire_department_rounded,
                                  value: '$routeCalories kcal',
                                  textColor: colors.textPrimary,
                                  iconColor: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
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
