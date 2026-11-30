import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Top header for Activity History screen.
/// Includes circular back button, title, subtitle, search/filter action buttons,
/// and an atmospheric hiker mountain sunrise illustration in the background.
class ActivityHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSearch;
  final VoidCallback? onFilter;

  const ActivityHeader({
    super.key,
    this.onBack,
    this.onSearch,
    this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background scenic hiker, sun, and rolling mountains
          Positioned(
            top: -24,
            right: -10,
            width: 220,
            height: 150,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _HikerHeaderArtPainter(isDark: isDark),
              ),
            ),
          ),

          // Foreground Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Circular Back Button
                _buildCircleButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: onBack ?? () => Navigator.maybePop(context),
                  bgColor: colors.circleButtonBg,
                  iconColor: colors.circleButtonIcon,
                  tooltip: 'Back',
                ),

                const SizedBox(width: 14),

                // Title and Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Activity History',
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
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Your walking journey & progress',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                            color: colors.textSecondary,
                            fontFamily: 'Inter',
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Action Buttons: Search & Filter
                _buildCircleButton(
                  icon: Icons.search_rounded,
                  onTap: onSearch ?? () {},
                  bgColor: colors.cardBackground,
                  iconColor: colors.textPrimary,
                  borderColor: colors.cardBorder,
                  tooltip: 'Search',
                ),

                const SizedBox(width: 10),

                _buildCircleButton(
                  icon: Icons.tune_rounded,
                  onTap: onFilter ?? () {},
                  bgColor: colors.cardBackground,
                  iconColor: colors.textPrimary,
                  borderColor: colors.cardBorder,
                  tooltip: 'Filter',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color bgColor,
    required Color iconColor,
    Color? borderColor,
    String? tooltip,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: borderColor != null
                ? Border.all(color: borderColor, width: 1.0)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

/// Atmospheric custom painter rendering the mountain sunset/sunrise, hiker, and leaves.
class _HikerHeaderArtPainter extends CustomPainter {
  final bool isDark;

  const _HikerHeaderArtPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Glowing sun
    final sunCenter = Offset(w * 0.48, h * 0.45);
    final sunRadius = 24.0;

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

    // Distant soft mountain layer
    final distantMountain = Path();
    distantMountain.moveTo(0, h * 0.72);
    distantMountain.quadraticBezierTo(w * 0.25, h * 0.42, w * 0.55, h * 0.65);
    distantMountain.quadraticBezierTo(w * 0.8, h * 0.50, w, h * 0.68);
    distantMountain.lineTo(w, h);
    distantMountain.lineTo(0, h);
    distantMountain.close();

    final distantPaint = Paint()
      ..color = isDark
          ? const Color(0xFF0F2E1E).withValues(alpha: 0.8)
          : const Color(0xFFCDE8C0).withValues(alpha: 0.75);
    canvas.drawPath(distantMountain, distantPaint);

    // Midground mountain ridge
    final midMountain = Path();
    midMountain.moveTo(w * 0.2, h);
    midMountain.quadraticBezierTo(w * 0.45, h * 0.58, w * 0.75, h * 0.72);
    midMountain.lineTo(w, h * 0.75);
    midMountain.lineTo(w, h);
    midMountain.close();

    final midPaint = Paint()
      ..color = isDark
          ? const Color(0xFF143D27).withValues(alpha: 0.9)
          : const Color(0xFFB0DC9E).withValues(alpha: 0.85);
    canvas.drawPath(midMountain, midPaint);

    // Summit rock on the right
    final rockPath = Path();
    final rx = w * 0.78;
    final ry = h * 0.70;
    rockPath.moveTo(rx - 32, h);
    rockPath.lineTo(rx - 14, ry + 12);
    rockPath.lineTo(rx + 8, ry);
    rockPath.lineTo(rx + 36, ry + 18);
    rockPath.lineTo(w, h);
    rockPath.close();

    final rockPaint = Paint()
      ..color = isDark ? const Color(0xFF1B2A20) : const Color(0xFF4A5568);
    canvas.drawPath(rockPath, rockPaint);

    // Hiker silhouette on summit
    final hx = rx + 6;
    final hy = ry;

    final hikerPaint = Paint()
      ..color = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1A365D)
      ..style = PaintingStyle.fill;

    final hikerAccentPaint = Paint()
      ..color = isDark ? const Color(0xFFA3E635) : const Color(0xFF16A34A)
      ..style = PaintingStyle.fill;

    // Head
    canvas.drawCircle(Offset(hx, hy - 25), 3.4, hikerPaint);

    // Torso / Jacket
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

    // Legs
    final legPaint = Paint()
      ..color = hikerPaint.color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    // Left leg
    canvas.drawLine(Offset(hx - 1.5, hy - 11), Offset(hx - 3.5, hy), legPaint);
    // Right leg forward on rock
    canvas.drawLine(Offset(hx + 1.5, hy - 11), Offset(hx + 4.5, hy + 2), legPaint);

    // Decorative floating leaves around hiker
    _drawLeaf(canvas, Offset(w * 0.12, h * 0.28), -0.4, isDark);
    _drawLeaf(canvas, Offset(w * 0.06, h * 0.44), 0.3, isDark);
    _drawLeaf(canvas, Offset(w * 0.94, h * 0.35), 0.5, isDark);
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
  bool shouldRepaint(covariant _HikerHeaderArtPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
