import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Visual 4-zone BMI spectrum indicator shared between
/// Weight History & BMI and BMI Calculator screens.
class BmiSpectrumBar extends StatelessWidget {
  final double bmi;
  final bool onDarkSurface;

  const BmiSpectrumBar({
    super.key,
    required this.bmi,
    this.onDarkSurface = false,
  });

  static Color categoryColor(double bmi, AppColorsExtension colors, bool isDark) {
    if (bmi < 18.5) return const Color(0xFF38BDF8);
    if (bmi < 25.0) {
      return isDark ? colors.limeAccent : const Color(0xFF16A34A);
    }
    if (bmi < 30.0) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Clamp scale cleanly between 14 and 38 for marker positioning.
    final normalized = ((bmi - 14.0) / 24.0).clamp(0.02, 0.98);
    final labelColor =
        onDarkSurface ? colors.thisWeekTextSecondary : colors.textSecondary;
    final markerColor =
        onDarkSurface ? Colors.white : categoryColor(bmi, colors, isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final markerCenter = width * normalized;
            return SizedBox(
              height: 22,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 6,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 9,
                        child: Row(
                          children: const [
                            // Underweight: 14..18.5 -> ~19%
                            Expanded(
                              flex: 19,
                              child: ColoredBox(color: Color(0xFF38BDF8)),
                            ),
                            // Normal: 18.5..25.0 -> ~27%
                            Expanded(
                              flex: 27,
                              child: ColoredBox(color: Color(0xFF22C55E)),
                            ),
                            // Overweight: 25.0..30.0 -> ~21%
                            Expanded(
                              flex: 21,
                              child: ColoredBox(color: Color(0xFFF59E0B)),
                            ),
                            // Obese: 30.0..38.0 -> ~33%
                            Expanded(
                              flex: 33,
                              child: ColoredBox(color: Color(0xFFEF4444)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (markerCenter - 7).clamp(0.0, width - 14),
                    top: 3,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: onDarkSurface
                            ? colors.primaryDarkGreenStart
                            : colors.cardBackground,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: markerColor,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _scaleLabel('18.5', labelColor),
            _scaleLabel('25.0', labelColor),
            _scaleLabel('30.0', labelColor),
          ],
        ),
      ],
    );
  }

  Widget _scaleLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: color,
        fontFamily: 'Inter',
      ),
    );
  }
}
