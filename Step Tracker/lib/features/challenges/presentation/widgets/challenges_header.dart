import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Header for Challenges & Rewards screen.
/// Displays title, 2-line subtitle, and the themed mountain hiker illustration fitted cleanly at bottom-right.
class ChallengesHeader extends StatelessWidget {
  const ChallengesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final artWidth = (screenWidth * 0.52).clamp(160.0, 225.0);

    return SizedBox(
      height: 86,
      child: ClipRect(
        child: Stack(
          children: [
            // Background mountain hiker illustration fitted cleanly on bottom-right
            Positioned(
              right: 0,
              bottom: 0,
              width: artWidth,
              height: 76,
              child: IgnorePointer(
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [Colors.transparent, Colors.white],
                    begin: Alignment.centerLeft,
                    end: Alignment(0.32, 0),
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    isDark
                        ? 'assets/images/dark/hiker_header.png'
                        : 'assets/images/light/hiker_header.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                    errorBuilder: (_, _, _) => const SizedBox(),
                  ),
                ),
              ),
            ),

            // Title & 2-line subtitle on the left
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 0.66,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
