import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/activity_entry.dart';

/// Summary hero card for Day, Week, Month, or Year periods with dark green gradient,
/// animated progress bar, and 3 key metric rows.
class WeekSummaryCard extends StatefulWidget {
  final WeekSummary summary;
  final String title;
  final String? dateRangeText;

  const WeekSummaryCard({
    super.key,
    required this.summary,
    this.title = 'This Week',
    this.dateRangeText,
  });

  @override
  State<WeekSummaryCard> createState() => _WeekSummaryCardState();
}

class _WeekSummaryCardState extends State<WeekSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    );
    _progressController.forward();
  }

  @override
  void didUpdateWidget(covariant WeekSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summary.totalSteps != widget.summary.totalSteps) {
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final summary = widget.summary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          gradient: colors.thisWeekGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F5B2E).withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Subtle organic decorative leaf pattern overlay
              Positioned(
                top: -12,
                right: 8,
                child: Opacity(
                  opacity: 0.22,
                  child: CustomPaint(
                    size: const Size(80, 80),
                    painter: _DecorativeLeafPainter(),
                  ),
                ),
              ),

              Positioned(
                bottom: -20,
                left: -10,
                child: Opacity(
                  opacity: 0.14,
                  child: CustomPaint(
                    size: const Size(70, 70),
                    painter: _DecorativeLeafPainter(flip: true),
                  ),
                ),
              ),

              // Main Card Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left Column: Date, Big Steps, Progress
                    Expanded(
                      flex: 11,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colors.thisWeekTextPrimary,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_month_outlined,
                                  size: 13,
                                  color: colors.thisWeekTextSecondary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  widget.dateRangeText ?? summary.formattedDateRange,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.thisWeekTextSecondary,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  summary.formattedSteps,
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: colors.thisWeekTextPrimary,
                                    fontFamily: 'Outfit',
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'steps',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: colors.thisWeekTextSecondary,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Progress bar
                          AnimatedBuilder(
                            animation: _progressAnimation,
                            builder: (context, child) {
                              final animatedFraction =
                                  summary.progressFraction * _progressAnimation.value;
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  height: 6,
                                  width: double.infinity,
                                  color: colors.thisWeekProgressBarBg,
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: animatedFraction.clamp(0.0, 1.0),
                                    child: Container(
                                      color: colors.thisWeekProgressFill,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${summary.progressPercent}% of ${summary.formattedTargetSteps} steps',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.thisWeekTextSecondary,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Center Vertical Thin Divider
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Container(
                        width: 1,
                        height: 94,
                        color: colors.thisWeekDivider,
                      ),
                    ),

                    // Right Column: 3 Metric Rows separated by horizontal dividers
                    Expanded(
                      flex: 9,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildMetricRow(
                            icon: Icons.directions_run_rounded,
                            iconColor: colors.thisWeekProgressFill,
                            value: '${summary.formattedKm} km',
                            textColor: colors.thisWeekTextPrimary,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Container(
                              height: 1,
                              color: colors.thisWeekDivider,
                            ),
                          ),
                          _buildMetricRow(
                            icon: Icons.local_fire_department_rounded,
                            iconColor: const Color(0xFFFF8A3D),
                            value: '${summary.formattedCalories} kcal',
                            textColor: colors.thisWeekTextPrimary,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Container(
                              height: 1,
                              color: colors.thisWeekDivider,
                            ),
                          ),
                          _buildMetricRow(
                            icon: Icons.timer_outlined,
                            iconColor: colors.thisWeekProgressFill,
                            value: summary.formattedDuration,
                            textColor: colors.thisWeekTextPrimary,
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
    );
  }

  Widget _buildMetricRow({
    required IconData icon,
    required Color iconColor,
    required String value,
    required Color textColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 9),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: 'Outfit',
              ),
              maxLines: 1,
            ),
          ),
        ),
      ],
    );
  }
}

/// Organic decorative leaves painter for card backdrop
class _DecorativeLeafPainter extends CustomPainter {
  final bool flip;

  const _DecorativeLeafPainter({this.flip = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.save();
    if (flip) {
      canvas.translate(size.width, size.height);
      canvas.scale(-1, -1);
    }

    // Stem
    final stem = Path();
    stem.moveTo(0, size.height * 0.8);
    stem.quadraticBezierTo(
      size.width * 0.4,
      size.height * 0.5,
      size.width * 0.85,
      size.height * 0.15,
    );
    final stemPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawPath(stem, stemPaint);

    // Leaves
    void drawLeaf(double x, double y, double w, double h, double angle) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final p = Path();
      p.moveTo(0, -h / 2);
      p.quadraticBezierTo(w / 2, 0, 0, h / 2);
      p.quadraticBezierTo(-w / 2, 0, 0, -h / 2);
      p.close();
      canvas.drawPath(p, paint);
      canvas.restore();
    }

    drawLeaf(size.width * 0.35, size.height * 0.55, 10, 18, -0.6);
    drawLeaf(size.width * 0.55, size.height * 0.40, 11, 20, 0.7);
    drawLeaf(size.width * 0.72, size.height * 0.25, 9, 16, -0.5);
    drawLeaf(size.width * 0.85, size.height * 0.15, 8, 14, 0.4);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DecorativeLeafPainter oldDelegate) =>
      oldDelegate.flip != flip;
}
