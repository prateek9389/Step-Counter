import 'package:flutter/material.dart';
import '../../theme/step_tracker_theme.dart';

/// 2. Greeting Hero section
/// Renders the scenic mountain sunrise hiker image in the background with a soft light overlay,
/// with the greeting text layered directly above it so it fits the frame properly and beautifully.
class GreetingHero extends StatelessWidget {
  final String greeting;
  final String userName;
  final String motivationalSubtext;

  const GreetingHero({
    super.key,
    required this.greeting,
    this.userName = 'Prateek Kumar',
    this.motivationalSubtext = 'Stay active, stay healthy!',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 104,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF09120E) : Colors.white,
          borderRadius: StepTrackerTheme.cardRadius,
          boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
        ),
        child: ClipRRect(
          borderRadius: StepTrackerTheme.cardRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Mountain Sunrise Hiker Image in the background, fitting the frame
              Image.asset(
                'assets/images/hiker_hero.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (_, _, _) => const _MountainHikerArtFallback(),
              ),

              // 2. Gradient wash over the background image (Dark obsidian in dark mode)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            const Color(0xFF09120E).withValues(alpha: 0.96),
                            const Color(0xFF09120E).withValues(alpha: 0.82),
                            const Color(0xFF09120E).withValues(alpha: 0.35),
                            Colors.transparent,
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.92),
                            Colors.white.withValues(alpha: 0.75),
                            Colors.white.withValues(alpha: 0.20),
                            Colors.transparent,
                          ],
                    stops: const [0.0, 0.48, 0.78, 1.0],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),

              // 3. Greeting text ("Good Afternoon,", "Prateek Kumar 👋", etc.) directly ABOVE it
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      greeting,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF8C9E94) : StepTrackerColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$userName 👋',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Outfit',
                          color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                        ),
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      motivationalSubtext,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? const Color(0xFF8C9E94) : StepTrackerColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
}

class _MountainHikerArtFallback extends StatelessWidget {
  const _MountainHikerArtFallback();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _MountainHikerCustomPainter(),
    );
  }
}

class _MountainHikerCustomPainter extends CustomPainter {
  const _MountainHikerCustomPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background sky gradient
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE0F2FE), Color(0xFFF0FDF4)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // Sunrise glow in the valley
    final sunCenter = Offset(w * 0.58, h * 0.45);
    final sunGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD166).withValues(alpha: 0.9),
          const Color(0xFFF77F00).withValues(alpha: 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: 36));
    canvas.drawCircle(sunCenter, 36, sunGlowPaint);

    final sunCorePaint = Paint()..color = const Color(0xFFFFDE59);
    canvas.drawCircle(sunCenter, 13, sunCorePaint);

    // Distant mountain peaks
    final backMountainPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF93C5FD).withValues(alpha: 0.75),
          const Color(0xFFCBD5E1).withValues(alpha: 0.3),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final backPath = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.7)
      ..lineTo(w * 0.2, h * 0.55)
      ..lineTo(w * 0.45, h * 0.65)
      ..lineTo(w * 0.68, h * 0.35)
      ..lineTo(w, h * 0.55)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(backPath, backMountainPaint);

    // Mid mountain range
    final midMountainPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF38BDF8), Color(0xFF1E40AF)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final midPath = Path()
      ..moveTo(w * 0.1, h)
      ..lineTo(w * 0.32, h * 0.58)
      ..lineTo(w * 0.52, h * 0.7)
      ..lineTo(w * 0.76, h * 0.4)
      ..lineTo(w, h * 0.58)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(midPath, midMountainPaint);

    // Rocky peak on the right
    final rockPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF334155), Color(0xFF0F172A)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final rockPath = Path()
      ..moveTo(w * 0.55, h)
      ..lineTo(w * 0.68, h * 0.7)
      ..lineTo(w * 0.82, h * 0.45)
      ..lineTo(w * 0.92, h * 0.52)
      ..lineTo(w, h * 0.6)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rockPath, rockPaint);

    // Hiker silhouette standing on the rock
    final hikerPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    final hx = w * 0.82;
    final hy = h * 0.45;

    // Head
    canvas.drawCircle(Offset(hx, hy - 20), 3.2, hikerPaint);
    // Torso / Backpack
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(hx - 4, hy - 17, 8, 10),
        const Radius.circular(2),
      ),
      hikerPaint,
    );
    // Legs
    final legPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(hx - 2, hy - 7), Offset(hx - 3, hy), legPaint);
    canvas.drawLine(Offset(hx + 2, hy - 7), Offset(hx + 3.5, hy), legPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
