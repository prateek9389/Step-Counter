import 'package:flutter/material.dart';

class RouteMapPainter extends CustomPainter {
  final Color backgroundColor;
  final Color roadColor;
  final Color parkColor;
  final Color routeColor;
  final bool isDark;

  RouteMapPainter({
    required this.backgroundColor,
    required this.roadColor,
    required this.parkColor,
    required this.routeColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Map Background
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Draw Stylized Park Patches
    final parkPaint = Paint()
      ..color = parkColor
      ..style = PaintingStyle.fill;

    // Top-left park
    final park1 = Path()
      ..moveTo(size.width * 0.05, size.height * 0.1)
      ..lineTo(size.width * 0.22, size.height * 0.08)
      ..lineTo(size.width * 0.18, size.height * 0.35)
      ..lineTo(size.width * 0.03, size.height * 0.3)
      ..close();
    canvas.drawPath(park1, parkPaint);

    // Top-right park
    final park2 = Path()
      ..moveTo(size.width * 0.75, size.height * 0.15)
      ..lineTo(size.width * 0.95, size.height * 0.12)
      ..lineTo(size.width * 0.92, size.height * 0.45)
      ..lineTo(size.width * 0.72, size.height * 0.4)
      ..close();
    canvas.drawPath(park2, parkPaint);

    // Bottom-center park
    final park3 = Path()
      ..moveTo(size.width * 0.38, size.height * 0.55)
      ..lineTo(size.width * 0.58, size.height * 0.52)
      ..lineTo(size.width * 0.55, size.height * 0.85)
      ..lineTo(size.width * 0.35, size.height * 0.8)
      ..close();
    canvas.drawPath(park3, parkPaint);

    // 3. Draw Stylized Grid of Streets
    final roadPaint = Paint()
      ..color = roadColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    // Diagonal angled street grid
    final roads = [
      // Major diagonal avenues
      [Offset(0, size.height * 0.25), Offset(size.width, size.height * 0.4)],
      [Offset(0, size.height * 0.6), Offset(size.width, size.height * 0.75)],
      // Cross streets
      [Offset(size.width * 0.15, 0), Offset(size.width * 0.35, size.height)],
      [Offset(size.width * 0.45, 0), Offset(size.width * 0.65, size.height)],
      [Offset(size.width * 0.75, 0), Offset(size.width * 0.95, size.height)],
      // Horizontal minor streets
      [Offset(0, size.height * 0.45), Offset(size.width, size.height * 0.45)],
      [Offset(0, size.height * 0.15), Offset(size.width, size.height * 0.15)],
    ];

    for (final road in roads) {
      canvas.drawLine(road[0], road[1], roadPaint);
    }

    // 4. Draw Glowing Lime Wavy Walking Route
    final routePath = Path();
    final startPoint = Offset(size.width * 0.18, size.height * 0.52);
    final endPoint = Offset(size.width * 0.82, size.height * 0.32);

    routePath.moveTo(startPoint.dx, startPoint.dy);
    routePath.cubicTo(
      size.width * 0.35,
      size.height * 0.25,
      size.width * 0.48,
      size.height * 0.65,
      size.width * 0.68,
      size.height * 0.35,
    );
    routePath.cubicTo(
      size.width * 0.72,
      size.height * 0.28,
      size.width * 0.77,
      size.height * 0.34,
      endPoint.dx,
      endPoint.dy,
    );

    // Glow underlay
    final glowPaint = Paint()
      ..color = routeColor.withValues(alpha: isDark ? 0.45 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);

    canvas.drawPath(routePath, glowPaint);

    // Sharp main route line
    final mainRoutePaint = Paint()
      ..color = routeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(routePath, mainRoutePaint);

    // 5. Draw Start Point (Green dot with white ring)
    final startOuterPaint = Paint()..color = Colors.white;
    final startInnerPaint = Paint()..color = routeColor;

    canvas.drawCircle(startPoint, 6.0, startOuterPaint);
    canvas.drawCircle(startPoint, 3.5, startInnerPaint);

    // 6. Draw Finish Flag Marker at End Point
    final flagBgPaint = Paint()
      ..color = const Color(0xFF07130D)
      ..style = PaintingStyle.fill;
    final flagBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final flagCenter = Offset(endPoint.dx, endPoint.dy - 6);
    final flagRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: flagCenter, width: 18, height: 16),
      const Radius.circular(5),
    );
    canvas.drawRRect(flagRect, flagBgPaint);
    canvas.drawRRect(flagRect, flagBorderPaint);

    // Small checkered flag icon representation
    final flagIconPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(flagCenter.dx - 4, flagCenter.dy - 4, 3, 3), flagIconPaint);
    canvas.drawRect(Rect.fromLTWH(flagCenter.dx - 1, flagCenter.dy - 1, 3, 3), flagIconPaint);
  }

  @override
  bool shouldRepaint(covariant RouteMapPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.roadColor != roadColor ||
        oldDelegate.parkColor != parkColor ||
        oldDelegate.routeColor != routeColor ||
        oldDelegate.isDark != isDark;
  }
}
