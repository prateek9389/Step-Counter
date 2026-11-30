import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Single diagnostic metric tile (Height, Weight, Age/Gender, Goal).
/// Features a tinted circular icon holder, colored metric label,
/// bold value with animated transition on edit, and responsive scaling.
class DiagnosticTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color backgroundColor;
  final Color iconHolderColor;
  final Color accentColor;

  const DiagnosticTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.backgroundColor,
    required this.iconHolderColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? colors.cardBorder : accentColor.withValues(alpha: 0.18),
          width: 1.0,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular Tinted Icon Holder
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconHolderColor,
              shape: BoxShape.circle,
              border: isDark
                  ? Border.all(
                      color: accentColor.withValues(alpha: 0.40),
                      width: 1.0,
                    )
                  : null,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 22,
                color: accentColor,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Label and Value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Category Label
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                      fontFamily: 'Inter',
                    ),
                    maxLines: 1,
                  ),
                ),
                const SizedBox(height: 3),
                // Animated Metric Value
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.2),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: FittedBox(
                    key: ValueKey<String>(value),
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                        fontFamily: 'Outfit',
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
