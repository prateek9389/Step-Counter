import 'package:flutter/material.dart';
import '../../domain/models/home_models.dart';
import 'ai_coach_card.dart';
import 'next_challenge_card.dart';

class CompanionCardsRow extends StatelessWidget {
  final NextChallengeInfo challengeInfo;
  final VoidCallback? onAiCoachTap;
  final VoidCallback? onChallengeTap;

  const CompanionCardsRow({
    super.key,
    this.challengeInfo = const NextChallengeInfo(),
    this.onAiCoachTap,
    this.onChallengeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AiCoachCard(
                onTap: onAiCoachTap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NextChallengeCard(
                info: challengeInfo,
                onTap: onChallengeTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
