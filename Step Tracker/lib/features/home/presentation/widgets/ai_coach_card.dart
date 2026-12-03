import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

class AiCoachCard extends StatelessWidget {
  final VoidCallback? onTap;

  const AiCoachCard({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: colors.cardBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
      ),
      elevation: isDark ? 0 : 2,
      shadowColor: const Color(0x0C0B2A17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
              // Robot image
              SizedBox(
                width: 38,
                height: 38,
                child: Image.asset(
                  'assets/images/robot_coach.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.smart_toy_rounded,
                    size: 26,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'AI Coach',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Get personalized fitness tips & plan',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Inter',
                        height: 1.2,
                        color: colors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              // Small circular chevron
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isDark ? colors.softGreenFill : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 15,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
