import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/profile_models.dart';
import 'diagnostic_tile.dart';

/// Section showing "Physical Diagnostics" heading with "Edit ✎" action
/// and a 2x2 grid of diagnostic metric tiles (Height, Weight, Age/Gender, Goal).
class DiagnosticsGrid extends StatelessWidget {
  final UserProfileData profile;
  final VoidCallback onEdit;

  const DiagnosticsGrid({
    super.key,
    required this.profile,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Heading + Edit Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Physical Diagnostics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: colors.viewAllActionColor,
                            fontFamily: 'Outfit',
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.edit_rounded,
                          size: 15,
                          color: colors.viewAllActionColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Row 1: Height & Weight
          Row(
            children: [
              Expanded(
                child: DiagnosticTile(
                  label: 'Height',
                  value: profile.formattedHeight,
                  icon: Icons.height_rounded,
                  backgroundColor: colors.profileDiagnosticHeightBg,
                  iconHolderColor: colors.profileDiagnosticHeightIconHolder,
                  accentColor: colors.profileDiagnosticHeightAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DiagnosticTile(
                  label: 'Weight',
                  value: profile.formattedWeight,
                  icon: Icons.monitor_weight_rounded,
                  backgroundColor: colors.profileDiagnosticWeightBg,
                  iconHolderColor: colors.profileDiagnosticWeightIconHolder,
                  accentColor: colors.profileDiagnosticWeightAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Row 2: Age / Gender & Goal (Steps)
          Row(
            children: [
              Expanded(
                child: DiagnosticTile(
                  label: 'Age / Gender',
                  value: profile.formattedAgeGender,
                  icon: Icons.person_rounded,
                  backgroundColor: colors.profileDiagnosticAgeGenderBg,
                  iconHolderColor: colors.profileDiagnosticAgeGenderIconHolder,
                  accentColor: colors.profileDiagnosticAgeGenderAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DiagnosticTile(
                  label: 'Goal (Steps)',
                  value: profile.formattedGoal,
                  icon: Icons.track_changes_rounded,
                  backgroundColor: colors.profileDiagnosticGoalBg,
                  iconHolderColor: colors.profileDiagnosticGoalIconHolder,
                  accentColor: colors.profileDiagnosticGoalAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
