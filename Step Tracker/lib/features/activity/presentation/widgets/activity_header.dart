import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';

/// Top header for Activity History screen.
/// Features circular back button, title, subtitle, search/filter actions,
/// and the themed mountain hiker background illustration fitted cleanly at bottom-right.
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
    final screenWidth = MediaQuery.of(context).size.width;
    final artWidth = (screenWidth * 0.54).clamp(165.0, 230.0);

    return SizedBox(
      height: 100,
      child: ClipRect(
        child: Stack(
          children: [
            // Scenic hiker background fitted cleanly on bottom-right with soft left fade
            Positioned(
              right: 0,
              bottom: 0,
              width: artWidth,
              height: 84,
              child: IgnorePointer(
                child: Opacity(
                  opacity: isDark ? 0.55 : 0.65,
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
            ),

            // Foreground Header Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Align(
                alignment: Alignment.center,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    HeaderCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: onBack ?? () => Navigator.maybePop(context),
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Activity History',
                              style: TextStyle(
                                fontSize: 22,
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
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                                fontFamily: 'Inter',
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    HeaderCircleButton(
                      icon: Icons.search_rounded,
                      onTap: onSearch ?? () {},
                      backgroundColor: colors.cardBackground,
                      iconColor: colors.homeHeaderBtnIcon,
                      borderColor: colors.cardBorder,
                      tooltip: 'Search',
                    ),
                    const SizedBox(width: 8),
                    HeaderCircleButton(
                      icon: Icons.tune_rounded,
                      onTap: onFilter ?? () {},
                      backgroundColor: colors.cardBackground,
                      iconColor: colors.homeHeaderBtnIcon,
                      borderColor: colors.cardBorder,
                      tooltip: 'Filter',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
