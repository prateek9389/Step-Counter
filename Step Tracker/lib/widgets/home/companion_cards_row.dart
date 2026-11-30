import 'package:flutter/material.dart';
import '../../theme/step_tracker_theme.dart';

/// 8. Two Companion Cards Side by Side (AI Coach & Next Challenge)
class CompanionCardsRow extends StatelessWidget {
  final VoidCallback? onAiCoachTap;
  final VoidCallback? onNextChallengeTap;
  final double challengeProgress;
  final String challengeTitle;
  final String challengeSubtitle;

  const CompanionCardsRow({
    super.key,
    this.onAiCoachTap,
    this.onNextChallengeTap,
    this.challengeProgress = 0.57,
    this.challengeTitle = 'Next Challenge',
    this.challengeSubtitle = 'Walk 12,000 steps today',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left: AI Coach Card
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onAiCoachTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? StepTrackerColors.darkCardSurface : StepTrackerColors.cardSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: isDark
                          ? Border.all(color: StepTrackerColors.darkCardBorder, width: 1.0)
                          : null,
                      boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Robot avatar
                        Image.asset(
                          'assets/images/robot_coach.png',
                          width: 42,
                          height: 42,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF10261D) : const Color(0xFFE0F2FE),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.smart_toy_rounded,
                              color: isDark ? StepTrackerColors.limeAccent : const Color(0xFF0284C7),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Title & Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'AI Coach',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Get personalized\nfitness tips & plan',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  height: 1.15,
                                  color: isDark
                                      ? StepTrackerColors.darkTextSecondary
                                      : StepTrackerColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),

                        // Circular chevron button
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1B2922) : const Color(0xFFCCFBF1),
                            shape: BoxShape.circle,
                            border: isDark
                                ? Border.all(color: const Color(0xFF283D31), width: 0.8)
                                : null,
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 9,
                            color: isDark ? StepTrackerColors.limeAccent : const Color(0xFF0D9488),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Right: Next Challenge Card
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onNextChallengeTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? StepTrackerColors.darkCardSurface : StepTrackerColors.cardSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: isDark
                          ? Border.all(color: StepTrackerColors.darkCardBorder, width: 1.0)
                          : null,
                      boxShadow: isDark ? null : StepTrackerColors.softCardShadow,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Trophy icon
                        Image.asset(
                          'assets/images/trophy_challenge.png',
                          width: 42,
                          height: 42,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF262112) : StepTrackerColors.goldLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: StepTrackerColors.goldTrophy,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Title, Subtitle & Progress Bar with %
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                challengeTitle,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                challengeSubtitle,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  height: 1.15,
                                  color: isDark
                                      ? StepTrackerColors.darkTextSecondary
                                      : StepTrackerColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 5),

                              // Progress bar + 57%
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: challengeProgress,
                                        minHeight: 4.5,
                                        backgroundColor: isDark
                                            ? const Color(0xFF14241B)
                                            : const Color(0xFFE5E7EB),
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          isDark
                                              ? StepTrackerColors.limeAccent
                                              : StepTrackerColors.greenAccent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${(challengeProgress * 100).toInt()}%',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? StepTrackerColors.darkTextSecondary
                                          : StepTrackerColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
