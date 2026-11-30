import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/home_models.dart';

class StatCardsRow extends StatelessWidget {
  final DailyStats stats;

  const StatCardsRow({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // 1. Calories
          Expanded(
            child: _StatCard(
              icon: Icons.local_fire_department_rounded,
              iconColor: colors.homeStatCaloriesIcon,
              label: 'Calories',
              value: '${stats.calories}',
              unit: 'kcal',
              gradient: colors.homeStatCaloriesGradient,
              borderColor: colors.homeStatCaloriesBorder,
              waveColor: colors.homeStatCaloriesWave,
            ),
          ),
          const SizedBox(width: 10),

          // 2. Distance
          Expanded(
            child: _StatCard(
              icon: Icons.location_on_rounded,
              iconColor: colors.homeStatDistanceIcon,
              label: 'Distance',
              value: stats.distanceKm.toStringAsFixed(1),
              unit: 'km',
              gradient: colors.homeStatDistanceGradient,
              borderColor: colors.homeStatDistanceBorder,
              waveColor: colors.homeStatDistanceWave,
            ),
          ),
          const SizedBox(width: 10),

          // 3. Active Time
          Expanded(
            child: _StatCard(
              icon: Icons.timer_outlined,
              iconColor: colors.homeStatActiveTimeIcon,
              label: 'Active Time',
              value: '${stats.activeMinutes}',
              unit: 'min',
              gradient: colors.homeStatActiveTimeGradient,
              borderColor: colors.homeStatActiveTimeBorder,
              waveColor: colors.homeStatActiveTimeWave,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;
  final LinearGradient gradient;
  final Color borderColor;
  final Color waveColor;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
    required this.gradient,
    required this.borderColor,
    required this.waveColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 74,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Organic wave painter in bottom-right corner
            Positioned(
              right: 0,
              bottom: 0,
              width: 55,
              height: 38,
              child: CustomPaint(
                painter: _StatWavePainter(waveColor),
              ),
            ),

            // Stat Content
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 16, color: iconColor),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Inter',
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Outfit',
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          unit,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Outfit',
                            color: colors.textSecondary,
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
    );
  }
}

class _StatWavePainter extends CustomPainter {
  final Color waveColor;

  _StatWavePainter(this.waveColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = waveColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(
      size.width * 0.35,
      size.height * 0.6,
      size.width * 0.65,
      size.height * 0.75,
    );
    path.quadraticBezierTo(
      size.width * 0.85,
      size.height * 0.85,
      size.width,
      0,
    );
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Second faint wave layer
    final paint2 = Paint()
      ..color = waveColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(size.width * 0.2, size.height);
    path2.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.45,
      size.width,
      size.height * 0.3,
    );
    path2.lineTo(size.width, size.height);
    path2.close();

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant _StatWavePainter oldDelegate) =>
      oldDelegate.waveColor != waveColor;
}
