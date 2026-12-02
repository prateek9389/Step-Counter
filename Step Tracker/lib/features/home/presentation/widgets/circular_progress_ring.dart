import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

class CircularProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final int percentage; // e.g. 68
  final double size;

  const CircularProgressRing({
    super.key,
    required this.progress,
    required this.percentage,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: progress),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final animatedPercent = (value * 100).round();

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: value,
                  ringTrackColor: colors.homeStepsRingTrack,
                  activeColor: colors.homeStepsProgressFill,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/green_sneaker_transparent.png',
                    width: size * 0.36,
                    height: size * 0.22,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.directions_run_rounded,
                      size: size * 0.22,
                      color: colors.homeStepsProgressFill,
                    ),
                  ),
                  SizedBox(height: size < 90 ? 1 : 2),
                  Text(
                    '$animatedPercent%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size < 90 ? 16 : 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color ringTrackColor;
  final Color activeColor;

  _RingPainter({
    required this.progress,
    required this.ringTrackColor,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.11;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Draw background track
    final trackPaint = Paint()
      ..color = ringTrackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    // Draw progress arc with rounded caps and gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    final startAngle = -pi / 2;
    final sweepAngle = 2 * pi * progress.clamp(0.0, 1.0);

    final sweepGradient = SweepGradient(
      startAngle: 0.0,
      endAngle: 2 * pi,
      colors: [
        activeColor.withValues(alpha: 0.7),
        activeColor,
      ],
      transform: const GradientRotation(-pi / 2),
    );

    final progressPaint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.ringTrackColor != ringTrackColor ||
        oldDelegate.activeColor != activeColor;
  }
}
