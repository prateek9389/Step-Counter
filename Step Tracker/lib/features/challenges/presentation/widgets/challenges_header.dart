import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Header for Challenges & Rewards screen.
/// Displays title, 2-line subtitle, and scenic mountain hiker sunrise illustration on the right.
class ChallengesHeader extends StatelessWidget {
  const ChallengesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 90,
      child: ClipRect(
        child: Stack(
          children: [
            // Background scenic hiker with sun & mountain hills, bounded cleanly
            Positioned(
              top: 0,
              right: 0,
              width: 175,
              height: 90,
              child: IgnorePointer(
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [Colors.transparent, Colors.white],
                    begin: Alignment.centerLeft,
                    end: Alignment(0.35, 0),
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: CustomPaint(
                    painter: _ChallengesHikerArtPainter(isDark: isDark),
                  ),
                ),
              ),
            ),

            // Title & 2-line subtitle on the left
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Challenges & Rewards',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                              fontFamily: 'Outfit',
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Complete challenges, earn rewards\nand unlock badges',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.normal,
                              color: colors.textSecondary,
                              fontFamily: 'Inter',
                              height: 1.3,
                            ),
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Spacer for right illustration
                  const SizedBox(width: 72),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Atmospheric custom vector painter for hiker walking on mountain ridge with sun & leaves.
class _ChallengesHikerArtPainter extends CustomPainter {
  final bool isDark;

  const _ChallengesHikerArtPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Glowing sun
    final sunCenter = Offset(w * 0.44, h * 0.44);
    final sunRadius = 22.0;

    final sunGlow = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [
                const Color(0xFFFDE047).withValues(alpha: 0.40),
                const Color(0xFFF59E0B).withValues(alpha: 0.15),
                Colors.transparent,
              ]
            : [
                const Color(0xFFFDE68A).withValues(alpha: 0.70),
                const Color(0xFFFEF3C7).withValues(alpha: 0.30),
                Colors.transparent,
              ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius * 2.2));
    canvas.drawCircle(sunCenter, sunRadius * 2.2, sunGlow);

    final sunPaint = Paint()
      ..color = isDark ? const Color(0xFFFACC15) : const Color(0xFFFCD34D);
    canvas.drawCircle(sunCenter, sunRadius, sunPaint);

    // Distant mountain
    final distantMountain = Path();
    distantMountain.moveTo(0, h * 0.75);
    distantMountain.quadraticBezierTo(w * 0.3, h * 0.48, w * 0.6, h * 0.68);
    distantMountain.quadraticBezierTo(w * 0.85, h * 0.52, w, h * 0.72);
    distantMountain.lineTo(w, h);
    distantMountain.lineTo(0, h);
    distantMountain.close();

    final distantPaint = Paint()
      ..color = isDark
          ? const Color(0xFF0F2E1E).withValues(alpha: 0.8)
          : const Color(0xFFCDE8C0).withValues(alpha: 0.75);
    canvas.drawPath(distantMountain, distantPaint);

    // Midground slope
    final midMountain = Path();
    midMountain.moveTo(w * 0.15, h);
    midMountain.quadraticBezierTo(w * 0.5, h * 0.60, w, h * 0.76);
    midMountain.lineTo(w, h);
    midMountain.close();

    final midPaint = Paint()
      ..color = isDark
          ? const Color(0xFF143D27).withValues(alpha: 0.9)
          : const Color(0xFFB0DC9E).withValues(alpha: 0.85);
    canvas.drawPath(midMountain, midPaint);

    // Foreground rock / grassy hill where hiker walks
    final rockPath = Path();
    final rx = w * 0.72;
    final ry = h * 0.68;
    rockPath.moveTo(rx - 30, h);
    rockPath.lineTo(rx - 10, ry + 12);
    rockPath.lineTo(rx + 10, ry);
    rockPath.lineTo(rx + 36, ry + 16);
    rockPath.lineTo(w, h);
    rockPath.close();

    final rockPaint = Paint()
      ..color = isDark ? const Color(0xFF1B2A20) : const Color(0xFF4A5568);
    canvas.drawPath(rockPath, rockPaint);

    // Hiker walking
    final hx = rx + 8;
    final hy = ry;

    final hikerPaint = Paint()
      ..color = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1A365D);

    final hikerAccentPaint = Paint()
      ..color = isDark ? const Color(0xFFA3E635) : const Color(0xFF16A34A);

    // Head
    canvas.drawCircle(Offset(hx, hy - 25), 3.4, hikerPaint);

    // Jacket
    final torso = Path();
    torso.moveTo(hx - 3, hy - 21);
    torso.lineTo(hx + 3, hy - 21);
    torso.lineTo(hx + 2.5, hy - 11);
    torso.lineTo(hx - 2.5, hy - 11);
    torso.close();
    canvas.drawPath(torso, hikerAccentPaint);

    // Backpack
    final backpack = Path();
    backpack.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(hx - 5.5, hy - 16), width: 4.8, height: 7.2),
      const Radius.circular(1.5),
    ));
    canvas.drawPath(backpack, hikerPaint);

    // Legs in stride
    final legPaint = Paint()
      ..color = hikerPaint.color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(hx - 1.5, hy - 11), Offset(hx - 4.5, hy + 2), legPaint);
    canvas.drawLine(Offset(hx + 1.5, hy - 11), Offset(hx + 5.0, hy), legPaint);

    // Leaves floating
    _drawLeaf(canvas, Offset(w * 0.94, h * 0.35), 0.5, isDark);
    _drawLeaf(canvas, Offset(w * 0.88, h * 0.55), -0.3, isDark);
  }

  void _drawLeaf(Canvas canvas, Offset center, double angle, bool isDark) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final leafPath = Path();
    leafPath.moveTo(0, -6);
    leafPath.quadraticBezierTo(4, -1, 0, 6);
    leafPath.quadraticBezierTo(-4, -1, 0, -6);
    leafPath.close();

    final leafPaint = Paint()
      ..color = (isDark ? const Color(0xFFA3E635) : const Color(0xFF16A34A))
          .withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;
    canvas.drawPath(leafPath, leafPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChallengesHikerArtPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
