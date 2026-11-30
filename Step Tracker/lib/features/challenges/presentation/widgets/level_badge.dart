import 'package:flutter/material.dart';

/// Hexagonal level badge with a star icon on top and "Lvl" / "1" level label.
class LevelBadge extends StatelessWidget {
  final int level;

  const LevelBadge({
    super.key,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomPaint(
      size: const Size(50, 56),
      painter: _HexagonBadgePainter(isDark: isDark),
      child: SizedBox(
        width: 50,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.star_rounded,
              size: 13,
              color: Color(0xFFFDE047), // Gold star
            ),
            const SizedBox(height: 1),
            Text(
              'Lvl',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFD1FAE5) : Colors.white,
                fontFamily: 'Inter',
                height: 1.0,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '$level',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Outfit',
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HexagonBadgePainter extends CustomPainter {
  final bool isDark;

  const _HexagonBadgePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    // 6-sided hexagon (pointed top & bottom)
    path.moveTo(w * 0.5, 0);
    path.lineTo(w, h * 0.25);
    path.lineTo(w, h * 0.75);
    path.lineTo(w * 0.5, h);
    path.lineTo(0, h * 0.75);
    path.lineTo(0, h * 0.25);
    path.close();

    // Fill gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: isDark
            ? [
                const Color(0xFF1B5E20),
                const Color(0xFF0F3819),
              ]
            : [
                const Color(0xFF2E7D32),
                const Color(0xFF1B5E20),
              ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, fillPaint);

    // Border
    final borderPaint = Paint()
      ..color = (isDark ? const Color(0xFFA3E635) : const Color(0xFF4ADE80))
          .withValues(alpha: 0.8)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _HexagonBadgePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
