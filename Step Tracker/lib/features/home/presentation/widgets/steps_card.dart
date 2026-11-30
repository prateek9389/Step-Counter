import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/home_models.dart';
import 'circular_progress_ring.dart';

class StepsCard extends StatelessWidget {
  final DailyStats stats;

  const StepsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 360;
    final ringSize = isCompact ? 80.0 : 96.0;
    final cardPadding = isCompact ? 16.0 : 22.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: colors.homeStepsCardGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F5B2E).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Decorative leaves custom painter in corners
            Positioned.fill(
              child: CustomPaint(
                painter: _CornerLeavesPainter(),
              ),
            ),

            // Card content
            Padding(
              padding: EdgeInsets.all(cardPadding),
              child: Row(
                children: [
                  // Left details column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header row: footprints + "Today's Steps"
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.directions_walk_rounded,
                                size: 18,
                                color: colors.homeStepsProgressFill,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                "Today's Steps",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Large Steps count + Goal
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                stats.formattedSteps,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'Outfit',
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '/ ${stats.formattedGoal}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Animated Lime Progress Bar
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.0, end: stats.percent),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 6,
                                backgroundColor:
                                    colors.homeStepsProgressBarTrack,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colors.homeStepsProgressFill,
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        // Target icon + Remaining steps to goal
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.gps_fixed_rounded,
                                size: 14,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${stats.formattedRemaining} steps to reach your goal',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: isCompact ? 10 : 16),

                  // Right: Circular Progress Ring
                  CircularProgressRing(
                    progress: stats.percent,
                    percentage: stats.percentInt,
                    size: ringSize,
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

class _CornerLeavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final leafPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    // Top right decorative leaf
    final pathTop = Path();
    pathTop.moveTo(size.width - 20, 0);
    pathTop.quadraticBezierTo(
      size.width - 35,
      35,
      size.width - 60,
      20,
    );
    pathTop.quadraticBezierTo(
      size.width - 35,
      5,
      size.width - 20,
      0,
    );
    canvas.drawPath(pathTop, leafPaint);

    // Bottom left leaf
    final pathBottom = Path();
    pathBottom.moveTo(10, size.height);
    pathBottom.quadraticBezierTo(
      35,
      size.height - 30,
      55,
      size.height - 15,
    );
    pathBottom.quadraticBezierTo(
      30,
      size.height - 5,
      10,
      size.height,
    );
    canvas.drawPath(pathBottom, leafPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
