import 'package:flutter/material.dart';
import '../../theme/step_tracker_theme.dart';

/// 4. Three Stats / KPI Cards Row (Calories, Distance, Active Time)
/// Pixel-faithful recreation matching the light and dark mockups:
/// - Standalone vibrant icons (no circular container background)
/// - Clean label and bold value + unit typography
/// - Soft organic fluid corner waves with smooth dual-layer gradients
class KpiStatsRow extends StatelessWidget {
  final int calories;
  final double distanceKm;
  final int activeTimeMin;
  final VoidCallback? onCaloriesTap;
  final VoidCallback? onDistanceTap;
  final VoidCallback? onActiveTimeTap;

  const KpiStatsRow({
    super.key,
    this.calories = 312,
    this.distanceKm = 4.8,
    this.activeTimeMin = 52,
    this.onCaloriesTap,
    this.onDistanceTap,
    this.onActiveTimeTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // 1. Calories Card
          Expanded(
            child: _KpiSingleCard(
              icon: Icons.local_fire_department_rounded,
              label: 'Calories',
              value: '$calories',
              unit: 'kcal',
              iconColor: isDark ? const Color(0xFFFF8A3D) : const Color(0xFFFF6B2C),
              primaryWaveColor: const Color(0xFFFF8A3D),
              secondaryWaveColor: isDark ? const Color(0xFF2E1A11) : const Color(0xFFFFEDD5),
              onTap: onCaloriesTap,
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 10),

          // 2. Distance Card
          Expanded(
            child: _KpiSingleCard(
              icon: Icons.location_on_rounded,
              label: 'Distance',
              value: distanceKm.toStringAsFixed(1),
              unit: 'km',
              iconColor: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
              primaryWaveColor: const Color(0xFF38BDF8),
              secondaryWaveColor: isDark ? const Color(0xFF102636) : const Color(0xFFBAE6FD),
              onTap: onDistanceTap,
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 10),

          // 3. Active Time Card
          Expanded(
            child: _KpiSingleCard(
              icon: Icons.timer_outlined,
              label: 'Active Time',
              value: '$activeTimeMin',
              unit: 'min',
              iconColor: isDark ? StepTrackerColors.limeAccent : const Color(0xFF16A34A),
              primaryWaveColor: isDark ? StepTrackerColors.limeAccent : const Color(0xFF4ADE80),
              secondaryWaveColor: isDark ? const Color(0xFF162D1F) : const Color(0xFFBBF7D0),
              onTap: onActiveTimeTap,
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiSingleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color iconColor;
  final Color primaryWaveColor;
  final Color secondaryWaveColor;
  final VoidCallback? onTap;
  final bool isDark;

  const _KpiSingleCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.iconColor,
    required this.primaryWaveColor,
    required this.secondaryWaveColor,
    this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 84,
          decoration: BoxDecoration(
            color: isDark ? StepTrackerColors.darkCardSurface : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: isDark
                ? Border.all(color: StepTrackerColors.darkCardBorder, width: 1.0)
                : null,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Fluid organic corner waves at bottom right
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 84,
                  height: 56,
                  child: CustomPaint(
                    painter: _KpiCornerWavePainter(
                      primaryColor: primaryWaveColor,
                      secondaryColor: secondaryWaveColor,
                      isDark: isDark,
                    ),
                  ),
                ),

                // Card contents: Top [Icon + Label], Bottom [Value + Unit]
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Row: Clean bare icon + Label (No circular background)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            icon,
                            color: iconColor,
                            size: 20,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? StepTrackerColors.darkTextSecondary
                                    : const Color(0xFF64748B),
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      // Bottom Row: Value + Unit (e.g. 312 kcal)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              value,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Outfit',
                                color: isDark ? Colors.white : const Color(0xFF111827),
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              unit,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Outfit',
                                color: isDark
                                    ? StepTrackerColors.darkTextSecondary
                                    : const Color(0xFF1F2937),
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

/// Organic fluid wave in bottom-right corner of KPI cards
class _KpiCornerWavePainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final bool isDark;

  const _KpiCornerWavePainter({
    required this.primaryColor,
    required this.secondaryColor,
    this.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft wide background organic wave
    final wave1Paint = Paint()
      ..shader = LinearGradient(
        colors: isDark
            ? [
                primaryColor.withValues(alpha: 0.25),
                primaryColor.withValues(alpha: 0.08),
                Colors.transparent,
              ]
            : [
                secondaryColor.withValues(alpha: 0.70),
                primaryColor.withValues(alpha: 0.25),
                Colors.transparent,
              ],
        stops: const [0.0, 0.6, 1.0],
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final path1 = Path()
      ..moveTo(0, h)
      ..cubicTo(
        w * 0.25,
        h * 0.82,
        w * 0.45,
        h * 0.38,
        w,
        h * 0.22,
      )
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path1, wave1Paint);

    // 2. Foreground crest wave with smooth curve
    final wave2Paint = Paint()
      ..shader = LinearGradient(
        colors: isDark
            ? [
                primaryColor.withValues(alpha: 0.35),
                primaryColor.withValues(alpha: 0.10),
              ]
            : [
                primaryColor.withValues(alpha: 0.40),
                secondaryColor.withValues(alpha: 0.25),
              ],
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
      ).createShader(Rect.fromLTWH(w * 0.2, h * 0.3, w * 0.8, h * 0.7));

    final path2 = Path()
      ..moveTo(w * 0.25, h)
      ..cubicTo(
        w * 0.50,
        h * 0.90,
        w * 0.68,
        h * 0.58,
        w,
        h * 0.45,
      )
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path2, wave2Paint);
  }

  @override
  bool shouldRepaint(covariant _KpiCornerWavePainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor ||
      oldDelegate.isDark != isDark;
}
