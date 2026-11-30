import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../theme/step_tracker_theme.dart';

/// 3. Today's Steps Hero Card with animated circular progress ring and progress bar
class TodayStepsCard extends StatefulWidget {
  final int currentSteps;
  final int goalSteps;
  final VoidCallback? onTap;

  const TodayStepsCard({
    super.key,
    this.currentSteps = 6842,
    this.goalSteps = 10000,
    this.onTap,
  });

  @override
  State<TodayStepsCard> createState() => _TodayStepsCardState();
}

class _TodayStepsCardState extends State<TodayStepsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    final targetProgress = widget.goalSteps > 0
        ? (widget.currentSteps / widget.goalSteps).clamp(0.0, 1.0)
        : 0.68;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: targetProgress,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animController.forward();
  }

  @override
  void didUpdateWidget(covariant TodayStepsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentSteps != widget.currentSteps ||
        oldWidget.goalSteps != widget.goalSteps) {
      final targetProgress = widget.goalSteps > 0
          ? (widget.currentSteps / widget.goalSteps).clamp(0.0, 1.0)
          : 0.68;
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: targetProgress,
      ).animate(
        CurvedAnimation(
          parent: _animController,
          curve: Curves.easeOutCubic,
        ),
      );
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String _formatNumber(int n) {
    return n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final remaining = widget.goalSteps > widget.currentSteps
        ? widget.goalSteps - widget.currentSteps
        : 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        borderRadius: StepTrackerTheme.heroCardRadius,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: StepTrackerTheme.heroCardRadius,
          child: Container(
            width: double.infinity,
            height: 156,
            decoration: BoxDecoration(
              borderRadius: StepTrackerTheme.heroCardRadius,
              gradient: isDark
                  ? StepTrackerTheme.darkHeroGradient
                  : const LinearGradient(
                      colors: [
                        StepTrackerColors.heroGradientStart,
                        StepTrackerColors.heroGradientMiddle,
                        StepTrackerColors.heroGradientEnd,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              border: isDark
                  ? Border.all(color: StepTrackerColors.darkHeroBorder, width: 1.2)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? const Color(0xFF0F3822).withValues(alpha: 0.35)
                      : StepTrackerColors.cyanAccent.withValues(alpha: 0.32),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: StepTrackerTheme.heroCardRadius,
              child: Stack(
                children: [
                  // Decorative translucent wave shapes at the bottom
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 60,
                    child: CustomPaint(
                      painter: _StepsCardWavePainter(isDark: isDark),
                    ),
                  ),

                  // Card Content Row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Footprints icon + Today's Steps
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _FootstepsIcon(isDark: isDark),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "Today's Steps",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Steps numbers
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: _formatNumber(widget.currentSteps),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 34,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Outfit',
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' / ${_formatNumber(widget.goalSteps)}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.78),
                                          fontSize: 17,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Animated Horizontal Progress Bar
                              AnimatedBuilder(
                                animation: _progressAnimation,
                                builder: (context, _) {
                                  return Container(
                                    height: 8.5,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF14261C)
                                          : Colors.white.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: _progressAnimation.value.clamp(0.0, 1.0),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: isDark
                                                ? const LinearGradient(
                                                    colors: [
                                                      StepTrackerColors.limeAccent,
                                                      StepTrackerColors.limeAccentLight,
                                                    ],
                                                  )
                                                : const LinearGradient(
                                                    colors: [
                                                      Color(0xFF5EEAD4),
                                                      Color(0xFF4ADE80),
                                                      Color(0xFFA1F9ED),
                                                    ],
                                                  ),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // Target Icon + Steps remaining
                              Row(
                                children: [
                                  Icon(
                                    Icons.gps_fixed_rounded,
                                    color: isDark
                                        ? StepTrackerColors.limeAccent.withValues(alpha: 0.9)
                                        : Colors.white.withValues(alpha: 0.8),
                                    size: 13,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${_formatNumber(remaining)} steps to reach your goal',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Right Column: Circular Progress Ring with Sneaker & Percentage
                        AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, _) {
                            final percentInt =
                                (_progressAnimation.value * 100).toInt();
                            return _AnimatedCircularRing(
                              progress: _progressAnimation.value,
                              percentText: '$percentInt%',
                              isDark: isDark,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular Progress Ring with custom painter and centered sneaker icon + percentage
class _AnimatedCircularRing extends StatelessWidget {
  final double progress;
  final String percentText;
  final bool isDark;

  const _AnimatedCircularRing({
    required this.progress,
    required this.percentText,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 102,
      height: 102,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background track and gradient progress arc
          CustomPaint(
            size: const Size(102, 102),
            painter: _CircularProgressRingPainter(progress: progress, isDark: isDark),
          ),

          // Sneaker icon above percentage in bold white
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.directions_run_rounded,
                color: isDark ? StepTrackerColors.limeAccent : Colors.white,
                size: 24,
              ),
              const SizedBox(height: 1),
              Text(
                percentText,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Outfit',
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Circular Progress Ring Painter with rounded caps and gradient sweep stroke
class _CircularProgressRingPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  const _CircularProgressRingPainter({required this.progress, this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = 9.0;
    final radius = (size.width - strokeWidth) / 2;

    // 1. Translucent background track
    final trackPaint = Paint()
      ..color = isDark
          ? const Color(0xFF14261C)
          : Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // 2. Gradient progress sweep
    if (progress > 0.0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final gradientPaint = Paint()
        ..shader = (isDark
            ? const SweepGradient(
                startAngle: -math.pi / 2,
                endAngle: 3 * math.pi / 2,
                colors: [
                  Color(0xFF84CC16), // Electric lime
                  Color(0xFFA3E635), // Bright lime
                  Color(0xFF84CC16), // Electric lime
                ],
              )
            : const SweepGradient(
                startAngle: -math.pi / 2,
                endAngle: 3 * math.pi / 2,
                colors: [
                  Color(0xFF5EEAD4), // Cyan
                  Color(0xFF4ADE80), // Green Accent
                  Color(0xFF22D3EE), // Bright teal
                ],
              )).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);

      canvas.drawArc(
        rect,
        -math.pi / 2, // Start at 12 o'clock
        sweepAngle,
        false,
        gradientPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}

class _FootstepsIcon extends StatelessWidget {
  final bool isDark;
  const _FootstepsIcon({this.isDark = false});

  @override
  Widget build(BuildContext context) {
    final iconColor = isDark ? StepTrackerColors.limeAccent : Colors.white;
    return Transform.rotate(
      angle: -0.2,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.pets_rounded, color: iconColor, size: 14),
          const SizedBox(width: 2),
          Icon(Icons.pets_rounded, color: iconColor, size: 11),
        ],
      ),
    );
  }
}

class _StepsCardWavePainter extends CustomPainter {
  final bool isDark;
  const _StepsCardWavePainter({this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final wave1Paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path1 = Path()
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.2,
        size.width * 0.7,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.8,
        size.width,
        size.height * 0.3,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path1, wave1Paint);

    final wave2Paint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF00E5FF).withValues(alpha: 0.2),
          const Color(0xFF00C9A7).withValues(alpha: 0.05),
        ],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path2 = Path()
      ..moveTo(size.width * 0.4, size.height)
      ..quadraticBezierTo(
        size.width * 0.65,
        size.height * 0.45,
        size.width,
        size.height * 0.6,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path2, wave2Paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
