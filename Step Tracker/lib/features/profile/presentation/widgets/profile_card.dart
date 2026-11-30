import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/profile_models.dart';

/// Hero profile card displaying user avatar with edit badge,
/// name, email, level chip, and decorative rolling-hills background.
class ProfileCard extends StatelessWidget {
  final UserProfileData profile;
  final VoidCallback onEditPhoto;

  const ProfileCard({
    super.key,
    required this.profile,
    required this.onEditPhoto,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: colors.profileCardGradient,
          border: Border.all(
            color: colors.profileCardBorder,
            width: isDark ? 1.2 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? colors.limeAccent.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: isDark ? 16 : 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Rolling hills decorative vector illustration at bottom-right
            Positioned(
              right: 0,
              bottom: 0,
              width: 170,
              height: 70,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ProfileCardHillsPainter(isDark: isDark),
                ),
              ),
            ),

            // Main Content Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Circular Avatar with edit badge
                  _buildAvatar(context, colors, isDark),

                  const SizedBox(width: 16),

                  // Name, Email, Level Chip
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            profile.name,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                              fontFamily: 'Outfit',
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            profile.email,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.textSecondary,
                              fontFamily: 'Inter',
                            ),
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Level Chip with Gold Star
                        _buildLevelChip(colors),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(
    BuildContext context,
    AppColorsExtension colors,
    bool isDark,
  ) {
    const double avatarSize = 92.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onEditPhoto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Circular Image / Initial Avatar
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? const Color(0xFF163E26) : const Color(0xFFD6EBC4),
              border: Border.all(
                color: colors.profileCardBorder,
                width: 2.0,
              ),
            ),
            child: ClipOval(
              child: profile.photoPath != null && profile.photoPath!.isNotEmpty
                  ? (profile.photoPath!.startsWith('http')
                      ? Image.network(
                          profile.photoPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
                        )
                      : Image.file(
                          File(profile.photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
                        ))
                  : _buildPlaceholder(),
            ),
          ),

          // Pencil Edit Badge at bottom-right
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.profileAvatarEditBg,
                border: Border.all(
                  color: isDark ? const Color(0xFF0F3D22) : Colors.white,
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.edit_rounded,
                  size: 14,
                  color: colors.profileAvatarEditIcon,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFC7DEB6),
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: 54,
          color: const Color(0xFF2C5E3B).withValues(alpha: 0.75),
        ),
      ),
    );
  }

  Widget _buildLevelChip(AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.profileLevelChipBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.profileLevelChipBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 15,
            color: Color(0xFFF59E0B), // Gold star
          ),
          const SizedBox(width: 4),
          Text(
            'Level ${profile.level}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.profileLevelChipText,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}

/// Faint rolling hills vector illustration drawn at the bottom-right of the profile card.
class _ProfileCardHillsPainter extends CustomPainter {
  final bool isDark;

  const _ProfileCardHillsPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back Hill
    final backHill = Path();
    backHill.moveTo(0, h * 0.90);
    backHill.quadraticBezierTo(w * 0.40, h * 0.35, w, h * 0.65);
    backHill.lineTo(w, h);
    backHill.lineTo(0, h);
    backHill.close();

    final backPaint = Paint()
      ..color = (isDark ? const Color(0xFF13482A) : const Color(0xFFC6E7B5))
          .withValues(alpha: isDark ? 0.45 : 0.65)
      ..style = PaintingStyle.fill;
    canvas.drawPath(backHill, backPaint);

    // Front Hill
    final frontHill = Path();
    frontHill.moveTo(w * 0.20, h);
    frontHill.quadraticBezierTo(w * 0.65, h * 0.50, w, h * 0.80);
    frontHill.lineTo(w, h);
    frontHill.close();

    final frontPaint = Paint()
      ..color = (isDark ? const Color(0xFF175734) : const Color(0xFFB4E09E))
          .withValues(alpha: isDark ? 0.60 : 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawPath(frontHill, frontPaint);
  }

  @override
  bool shouldRepaint(covariant _ProfileCardHillsPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
