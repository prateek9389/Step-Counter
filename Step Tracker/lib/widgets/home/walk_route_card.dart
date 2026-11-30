import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/step_tracker_theme.dart';
import '../live_map_card.dart';

/// 6. Your Walk Route Card with live map telemetry (same map that opens up when start tracking)
class WalkRouteCard extends StatelessWidget {
  final double distanceKm;
  final int durationMin;
  final int calories;
  final bool isGpsTracked;
  final List<GeoPoint>? routePoints;
  final VoidCallback? onTap;

  const WalkRouteCard({
    super.key,
    this.distanceKm = 4.8,
    this.durationMin = 52,
    this.calories = 312,
    this.isGpsTracked = true,
    this.routePoints,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? StepTrackerColors.darkCardSurface : StepTrackerColors.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: isDark
                  ? Border.all(color: StepTrackerColors.darkCardBorder, width: 1.0)
                  : null,
              boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Map Icon + Title + GPS Tracked Pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.map_outlined,
                                color: isDark ? StepTrackerColors.limeAccent : const Color(0xFF0F766E),
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Your Walk Route',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isGpsTracked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF14261C) : StepTrackerColors.gpsGreenBg,
                            borderRadius: BorderRadius.circular(20),
                            border: isDark
                                ? Border.all(color: const Color(0xFF1F3D2A), width: 1.0)
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3.2,
                                backgroundColor: isDark
                                    ? StepTrackerColors.limeAccent
                                    : StepTrackerColors.gpsGreenText,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'GPS Tracked',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? StepTrackerColors.limeAccent
                                      : StepTrackerColors.gpsGreenText,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // Map View: Live Map (the same live map that opens up when start tracking)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: LiveMapCard(
                    points: routePoints ?? const [],
                    height: 125,
                    interactive: false,
                    onTap: onTap,
                  ),
                ),

                // Bottom stats strip with 3 items separated by dividers
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      // Distance
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _buildRouteStatItem(
                            icon: Icons.straighten_rounded,
                            label: '${distanceKm.toStringAsFixed(1)} km',
                            isDark: isDark,
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 22,
                        color: isDark ? const Color(0xFF1E2C23) : const Color(0xFFE2E8F0),
                      ),

                      // Duration
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _buildRouteStatItem(
                            icon: Icons.timer_outlined,
                            label: '$durationMin min',
                            isDark: isDark,
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 22,
                        color: isDark ? const Color(0xFF1E2C23) : const Color(0xFFE2E8F0),
                      ),

                      // Calories
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _buildRouteStatItem(
                            icon: Icons.local_fire_department_outlined,
                            label: '$calories kcal',
                            isDark: isDark,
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
      ),
    );
  }

  Widget _buildRouteStatItem({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: isDark ? Colors.white : StepTrackerColors.textPrimary,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : StepTrackerColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

