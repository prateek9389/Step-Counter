import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../widgets/common/floating_page_header.dart';
import '../../../../widgets/home/home_bottom_nav.dart';
import 'controllers/profile_controller.dart';
import 'screens/health_reports_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/weight_history_screen.dart';
import 'widgets/diagnostics_grid.dart';
import 'widgets/edit_diagnostics_sheet.dart';
import 'widgets/profile_card.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_menu_card.dart';

/// Single, pixel-faithful Profile Screen driven entirely by ThemeExtension tokens.
/// Recreates both Light and Dark modes faithfully from reference mockups.
class ProfileScreen extends ConsumerStatefulWidget {
  final bool showBottomNav;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onBackToHome;

  const ProfileScreen({
    super.key,
    this.showBottomNav = true,
    this.onTabSelected,
    this.onBackToHome,
  });

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else if (widget.onTabSelected != null) {
      widget.onTabSelected!(0); // Switch to Home tab
    }
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProfileSettingsScreen(),
      ),
    );
  }

  void _onLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final colors = ctx.appColors;
        return AlertDialog(
          backgroundColor: colors.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Log Out',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontFamily: 'Outfit',
            ),
          ),
          content: Text(
            'Are you sure you want to log out of Step Tracker?',
            style: TextStyle(color: colors.textSecondary, fontFamily: 'Inter'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await ref.read(firebaseAuthServiceProvider).signOut();
                } catch (_) {}
                if (mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (route) => false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }

  void _openEditDiagnosticsSheet() {
    final profile = ref.read(userProfileControllerProvider);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return EditDiagnosticsSheet(
          profile: profile,
          onSave: ({
            required double heightCm,
            required double weightKg,
            required int age,
            required String gender,
            required int dailyStepGoal,
          }) {
            ref.read(userProfileControllerProvider.notifier).updateDiagnostics(
                  heightCm: heightCm,
                  weightKg: weightKg,
                  age: age,
                  gender: gender,
                  dailyStepGoal: dailyStepGoal,
                );
          },
        );
      },
    );
  }

  void _openPhotoPicker() {
    final colors = context.appColors;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Profile Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                    fontFamily: 'Outfit',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(Icons.camera_alt_rounded, color: colors.limeAccent),
                  title: Text(
                    'Take Photo',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                      fontFamily: 'Inter',
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(bottomSheetCtx);
                    try {
                      final file = await _imagePicker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 85,
                      );
                      if (file != null) {
                        ref
                            .read(userProfileControllerProvider.notifier)
                            .updatePhoto(file.path);
                      }
                    } catch (e) {
                      debugPrint('Camera pick error: $e');
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library_rounded, color: colors.limeAccent),
                  title: Text(
                    'Choose from Gallery',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                      fontFamily: 'Inter',
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(bottomSheetCtx);
                    try {
                      final file = await _imagePicker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 85,
                      );
                      if (file != null) {
                        ref
                            .read(userProfileControllerProvider.notifier)
                            .updatePhoto(file.path);
                      }
                    } catch (e) {
                      debugPrint('Gallery pick error: $e');
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                      fontFamily: 'Inter',
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetCtx);
                    ref
                        .read(userProfileControllerProvider.notifier)
                        .updatePhoto(null);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSection(int index, Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 320 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1.0 - value)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = ref.watch(userProfileControllerProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.light,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      child: Scaffold(
        backgroundColor: colors.background,
        body: Container(
          decoration: BoxDecoration(
            color: colors.hasGradientBackground ? null : colors.background,
            gradient: colors.hasGradientBackground
                ? LinearGradient(
                    colors: [colors.background, colors.backgroundGradientEnd],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                // Scrollable Content with floating header
                FloatingScrollHeaderLayout(
                  headerHeight: 64,
                  header: ProfileHeader(
                    onSettingsTap: _openSettings,
                  ),
                  bodyBuilder: (context, topInset) => CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: SizedBox(height: topInset)),

                    const SliverToBoxAdapter(child: SizedBox(height: 2)),

                    // 2. Profile Hero Card (Avatar with edit badge, Name, Email, Level chip)
                    SliverToBoxAdapter(
                      child: _buildAnimatedSection(
                        0,
                        ProfileCard(
                          profile: profile,
                          onEditPhoto: _openPhotoPicker,
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 18)),

                    // 3. Physical Diagnostics Section (Heading + Edit action + 2x2 Grid)
                    SliverToBoxAdapter(
                      child: _buildAnimatedSection(
                        1,
                        DiagnosticsGrid(
                          profile: profile,
                          onEdit: _openEditDiagnosticsSheet,
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 14)),

                    // 4. Weight History & BMI Menu Card
                    SliverToBoxAdapter(
                      child: _buildAnimatedSection(
                        2,
                        ProfileMenuCard(
                          title: 'Weight History & BMI',
                          subtitle: 'Current BMI: ${profile.formattedBmi}',
                          icon: Icons.monitor_weight_outlined,
                          iconHolderColor: colors.profileMenuBmiIconHolder,
                          iconColor: colors.profileMenuBmiAccent,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const WeightHistoryScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 12)),

                    // 5. Weekly Health Reports Menu Card
                    SliverToBoxAdapter(
                      child: _buildAnimatedSection(
                        3,
                        ProfileMenuCard(
                          title: 'Weekly Health Reports',
                          subtitle: 'AI health summaries and fitness trends.',
                          icon: Icons.bar_chart_rounded,
                          iconHolderColor: colors.profileMenuReportsIconHolder,
                          iconColor: colors.profileMenuReportsAccent,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const HealthReportsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 12)),

                    // 6. Log Out Card
                    SliverToBoxAdapter(
                      child: _buildAnimatedSection(
                        4,
                        ProfileMenuCard(
                          title: 'Log Out',
                          subtitle: 'Sign out of your Step Tracker account',
                          icon: Icons.logout_rounded,
                          iconHolderColor: Colors.redAccent.withValues(
                            alpha: isDark ? 0.16 : 0.10,
                          ),
                          iconColor: Colors.redAccent,
                          titleColor: Colors.redAccent,
                          chevronColor: Colors.redAccent.withValues(alpha: 0.7),
                          onTap: _onLogout,
                        ),
                      ),
                    ),

                    // Bottom padding to clear floating nav
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: widget.showBottomNav
                            ? 84
                            : MediaQuery.paddingOf(context).bottom + 14,
                      ),
                    ),
                  ],
                  ),
                ),

                // Floating Bottom Nav Bar (Profile active = index 4)
                if (widget.showBottomNav)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: HomeBottomNav(
                      selectedIndex: 4, // Profile tab is active
                      onTabSelected: (index) {
                        if (widget.onTabSelected != null) {
                          widget.onTabSelected!(index);
                        } else if (index == 0) {
                          _handleBack();
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
