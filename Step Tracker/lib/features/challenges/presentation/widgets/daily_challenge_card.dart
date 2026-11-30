import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/challenge_models.dart';
import 'coin_reward_chip.dart';

/// Highlighted Daily Challenge card with bullseye target graphic,
/// background hills illustration, lime progress bar, and reward chip.
class DailyChallengeCard extends StatefulWidget {
  final ChallengeItem challenge;
  final VoidCallback? onTap;

  const DailyChallengeCard({
    super.key,
    required this.challenge,
    this.onTap,
  });

  @override
  State<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    );
    _progressController.forward();
  }

  @override
  void didUpdateWidget(covariant DailyChallengeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.progress != widget.challenge.progress) {
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final item = widget.challenge;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: colors.challengeDailyCardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: colors.cardBorder,
                width: colors.cardBorderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // Faint scenic hills & trees vector art in the background
                  Positioned(
                    top: 0,
                    right: 48,
                    width: 130,
                    height: 80,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _DailyChallengeHillsPainter(isDark: isDark),
                      ),
                    ),
                  ),

                  // Card Foreground
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        // Top Row: Bullseye Icon + Title/Subtitle + Reward Chip
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bullseye Target Icon
                            _buildBullseyeIcon(colors, isDark),

                            const SizedBox(width: 12),

                            // Title & Description
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                      fontFamily: 'Outfit',
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.description,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: colors.textSecondary,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // +50 Coin Reward Chip
                            CoinRewardChip(coins: item.rewardCoins),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Bottom Row: Lime Progress Bar + "0 / 5,000"
                        Row(
                          children: [
                            // Lime Progress Bar
                            Expanded(
                              flex: 7,
                              child: AnimatedBuilder(
                                animation: _progressAnimation,
                                builder: (context, child) {
                                  final fill =
                                      item.progressFraction * _progressAnimation.value;
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Container(
                                      height: 6,
                                      color: colors.cardProgressBarBg,
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: fill.clamp(0.0, 1.0),
                                        child: Container(
                                          color: colors.limeAccent,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Progress numbers (e.g. "0 / 5,000")
                            Expanded(
                              flex: 3,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  item.formattedProgress,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: colors.textPrimary,
                                    fontFamily: 'Outfit',
                                  ),
                                ),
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
    );
  }

  Widget _buildBullseyeIcon(AppColorsExtension colors, bool isDark) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF143823) : const Color(0xFFD7EFCB),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.track_changes_rounded,
          size: 26,
          color: colors.limeAccent,
        ),
      ),
    );
  }
}

/// Faint scenic hills and pine trees painter for the daily card background.
class _DailyChallengeHillsPainter extends CustomPainter {
  final bool isDark;

  const _DailyChallengeHillsPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final hill = Path();
    hill.moveTo(0, h * 0.95);
    hill.quadraticBezierTo(w * 0.45, h * 0.40, w, h * 0.70);
    hill.lineTo(w, h);
    hill.lineTo(0, h);
    hill.close();

    final hillPaint = Paint()
      ..color = (isDark ? const Color(0xFF184D2B) : const Color(0xFFC7E8BC))
          .withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hill, hillPaint);

    // Pine trees on hill
    _drawPine(canvas, w * 0.42, h * 0.48, 11, 20);
    _drawPine(canvas, w * 0.58, h * 0.42, 13, 24);
    _drawPine(canvas, w * 0.75, h * 0.52, 10, 18);
  }

  void _drawPine(Canvas canvas, double x, double y, double w, double h) {
    final pinePaint = Paint()
      ..color = (isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A))
          .withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final p = Path();
    p.moveTo(x, y - h);
    p.lineTo(x - w / 2, y);
    p.lineTo(x + w / 2, y);
    p.close();
    canvas.drawPath(p, pinePaint);
  }

  @override
  bool shouldRepaint(covariant _DailyChallengeHillsPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
