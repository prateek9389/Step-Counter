import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';

/// Gold coin icon rendered as a circular golden badge with a center star.
class GoldCoinIcon extends StatelessWidget {
  final double size;

  const GoldCoinIcon({
    super.key,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Color(0xFFFDE047),
            Color(0xFFD97706),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x3DF59E0B),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.star_rounded,
          size: size * 0.65,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Pill chip displaying a gold coin and coin reward amount (e.g. "+50", "+300").
class CoinRewardChip extends StatelessWidget {
  final int coins;

  const CoinRewardChip({
    super.key,
    required this.coins,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.coinChipBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GoldCoinIcon(size: 16),
          const SizedBox(width: 5),
          Text(
            '+$coins',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontFamily: 'Outfit',
            ),
          ),
        ],
      ),
    );
  }
}
