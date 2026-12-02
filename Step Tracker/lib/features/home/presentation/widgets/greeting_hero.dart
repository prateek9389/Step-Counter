import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

class GreetingHero extends StatelessWidget {
  final String userName;
  final String greetingText;

  const GreetingHero({
    super.key,
    required this.userName,
    this.greetingText = 'Good Morning,',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final artWidth = (screenWidth * 0.56).clamp(170.0, 250.0);

    return SizedBox(
      height: 108,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Hiker Illustration flush on the bottom right
          Positioned(
            right: 0,
            bottom: 0,
            width: artWidth,
            height: 98,
            child: IgnorePointer(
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

          // Greeting text column on the left
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.68,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      greetingText,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Outfit',
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${userName.isNotEmpty ? userName : 'Prateek Kumar'} 👋',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Outfit',
                        letterSpacing: -0.4,
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Stay active, stay healthy!',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Inter',
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
