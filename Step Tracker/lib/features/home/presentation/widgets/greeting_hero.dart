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

    return SizedBox(
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Hiker Illustration (top right)
          Positioned(
            right: 0,
            top: -10,
            width: 200,
            height: 130,
            child: Image.asset(
              isDark
                  ? 'assets/images/dark/hiker_header.png'
                  : 'assets/images/light/hiker_header.png',
              fit: BoxFit.contain,
              alignment: Alignment.topRight,
              errorBuilder: (_, _, _) => const SizedBox(),
            ),
          ),

          // Greeting text column
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
