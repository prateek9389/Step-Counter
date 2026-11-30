import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/step_tracker_theme.dart';
import '../../widgets/home/step_tracker_logo_icon.dart';
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_profile.dart';

/// Personal Info Screen styled with the StepTracker Home Page theme
/// and the exact KPI colors of Calories (orange), Distance (blue),
/// and Active Time (green).
/// Designed as a compact, non-scrollable single-page layout that fits
/// cleanly on all phone screens without vertical overflow.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  late final TextEditingController _nameController;
  String _selectedGender = 'Male';
  int _age = 26;
  double _height = 178.0;
  double _weight = 74.0;
  double _dailyGoal = 10000.0;
  double _stepLength = 72.0;
  String? _customAvatarUrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    String defaultName = '';
    try {
      defaultName = FirebaseAuth.instance.currentUser?.displayName ?? '';
    } catch (_) {}

    final profile = ref.read(profileStreamProvider).asData?.value;
    if (profile != null) {
      _nameController = TextEditingController(text: profile.name);
      _selectedGender = profile.gender;
      _age = profile.age;
      _height = profile.height;
      _weight = profile.weight;
      _dailyGoal = profile.dailyGoal.toDouble();
      _stepLength = profile.stepLength;

      if (profile.photoUrl.isNotEmpty) {
        _customAvatarUrl = profile.photoUrl;
      }
    } else {
      _nameController = TextEditingController(text: defaultName);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _showManualInputDialog({
    required String title,
    required num currentValue,
    required num min,
    required num max,
    required Color accentColor,
    required Function(num) onSave,
    bool isInt = false,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = TextEditingController(
      text: isInt ? currentValue.toInt().toString() : currentValue.toStringAsFixed(1),
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Enter $title',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: isDark ? Colors.white : StepTrackerColors.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  autofocus: true,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Between $min and $max',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFD),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: accentColor, width: 1.8),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Allowed range: $min - $max',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final val = num.tryParse(controller.text);
                if (val != null && val >= min && val <= max) {
                  onSave(val);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please enter a valid number between $min and $max'),
                      backgroundColor: const Color(0xFFEF4444),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      final existingProfile = ref.read(profileStreamProvider).asData?.value;

      final newProfile = existingProfile != null
          ? existingProfile.copyWith(
              name: _nameController.text.trim(),
              photoUrl: _customAvatarUrl ?? '',
              height: double.parse(_height.toStringAsFixed(1)),
              weight: double.parse(_weight.toStringAsFixed(1)),
              age: _age,
              gender: _selectedGender,
              dailyGoal: _dailyGoal.toInt(),
              stepLength: double.parse(_stepLength.toStringAsFixed(1)),
              lastLogin: DateTime.now(),
            )
          : UserProfile(
              uid: user.uid,
              name: _nameController.text.trim(),
              email: user.email ?? '',
              photoUrl: _customAvatarUrl ?? '',
              height: double.parse(_height.toStringAsFixed(1)),
              weight: double.parse(_weight.toStringAsFixed(1)),
              age: _age,
              gender: _selectedGender,
              dailyGoal: _dailyGoal.toInt(),
              stepLength: double.parse(_stepLength.toStringAsFixed(1)),
              createdAt: DateTime.now(),
              lastLogin: DateTime.now(),
            );

      await ref.read(profileRepositoryProvider).saveProfile(newProfile);

      if (mounted) {
        setState(() => _isSaving = false);
        Navigator.of(context).pushReplacementNamed('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save profile: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String? userEmail;
    try {
      userEmail = FirebaseAuth.instance.currentUser?.email;
    } catch (_) {}

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : StepTrackerColors.backgroundLightTop,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? null : StepTrackerTheme.pageBackgroundGradient,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = constraints.maxHeight;

              // Proportional spacing calculation based on viewport height.
              // Baseline is ~480dp. On taller devices (640dp to 932dp),
              // extra space is smoothly distributed so the content fills the complete page.
              final extraSpace = (availableHeight - 480.0).clamp(0.0, 360.0);

              final horizontalPadding = extraSpace > 100 ? 20.0 : 16.0;
              final verticalPadding = 8.0 + extraSpace * 0.015;

              final gapHeaderToTitle = 6.0 + extraSpace * 0.03;
              final gapTitleToIdentity = 8.0 + extraSpace * 0.075;
              final gapIdentityToMetrics = 8.0 + extraSpace * 0.075;
              final gapMetricsToButton = 10.0 + extraSpace * 0.13;

              final identityPaddingV = 8.0 + extraSpace * 0.02;
              final metricsPaddingV = 8.0 + extraSpace * 0.025;
              final sliderPaddingV = 2.0 + extraSpace * 0.012;
              final sliderHeight = 18.0 + extraSpace * 0.02;
              final nameFieldHeight = 38.0 + extraSpace * 0.025;
              final genderPillHeight = 28.0 + extraSpace * 0.02;
              final buttonHeight = 44.0 + extraSpace * 0.025;
              final iconSize = 13.0 + extraSpace * 0.008;
              final titleFontSize = 22.0 + extraSpace * 0.01;

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: availableHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── 1. Top Brand Header ────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StepTrackerLogoIcon(
                                    width: 26 + extraSpace * 0.015,
                                    height: 26 + extraSpace * 0.015,
                                    borderRadius: 7.5,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: RichText(
                                      overflow: TextOverflow.ellipsis,
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Step',
                                            style: TextStyle(
                                              fontSize: 18 + extraSpace * 0.008,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'Outfit',
                                              color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'Tracker',
                                            style: TextStyle(
                                              fontSize: 18 + extraSpace * 0.008,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'Outfit',
                                              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFD1FAE5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6.5,
                                    height: 6.5,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Step 2 of 2',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: gapHeaderToTitle),

                        // ── 2. Title & Subtitle ─────────────────────────
                        Text(
                          'Personal Info',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.w800,
                            fontSize: titleFontSize,
                            letterSpacing: -0.4,
                            color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Set your physical telemetry for accurate step lengths and calorie burn.',
                          style: TextStyle(
                            fontSize: 11.5 + extraSpace * 0.005,
                            height: 1.25,
                            color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        SizedBox(height: gapTitleToIdentity),

                        // ── 3. Identity Card (Name + Gender) ────────────
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 14.0, vertical: identityPaddingV),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                            ),
                            boxShadow: isDark
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : StepTrackerColors.softCardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Identity Section Header
                              Row(
                                children: [
                                  Icon(
                                    Icons.badge_outlined,
                                    size: 15,
                                    color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Personal Details',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Outfit',
                                      color: isDark ? const Color(0xFFCBD5E1) : StepTrackerColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Name Input
                              SizedBox(
                                height: nameFieldHeight,
                                child: TextField(
                                  controller: _nameController,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintText: 'Enter your full name',
                                    hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                      size: 18,
                                      color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                                    ),
                                    suffixIcon: userEmail != null
                                        ? Tooltip(
                                            message: userEmail,
                                            child: const Icon(
                                              Icons.verified_user_rounded,
                                              size: 16,
                                              color: Color(0xFF10B981),
                                            ),
                                          )
                                        : null,
                                    filled: true,
                                    fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFD),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Gender Selector Pills
                              Row(
                                children: [
                                  Text(
                                    'Gender:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? const Color(0xFFCBD5E1) : StepTrackerColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Row(
                                      children: ['Male', 'Female', 'Other'].map((gender) {
                                        final isSelected = _selectedGender == gender;
                                        return Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 2.5),
                                            child: InkWell(
                                              onTap: () => setState(() => _selectedGender = gender),
                                              borderRadius: BorderRadius.circular(8),
                                              child: Container(
                                                height: genderPillHeight,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  gradient: isSelected
                                                      ? (isDark
                                                          ? null
                                                          : const LinearGradient(
                                                              colors: [
                                                                Color(0xFF00C9A7),
                                                                Color(0xFF0EA5E9),
                                                              ],
                                                            ))
                                                      : null,
                                                  color: isSelected
                                                      ? (isDark ? const Color(0xFF84CC16) : null)
                                                      : (isDark
                                                          ? const Color(0xFF0F172A)
                                                          : const Color(0xFFF1F5F9)),
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? Colors.transparent
                                                        : (isDark
                                                            ? const Color(0xFF334155)
                                                            : const Color(0xFFE2E8F0)),
                                                  ),
                                                ),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                                    child: Text(
                                                      gender,
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                                        color: isSelected
                                                            ? (isDark ? const Color(0xFF07130D) : Colors.white)
                                                            : (isDark
                                                                ? const Color(0xFF94A3B8)
                                                                : StepTrackerColors.textSecondary),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: gapIdentityToMetrics),

                        // ── 4. Metrics Card (With Exact Home KPI Colors) ─
                        Container(
                          padding: EdgeInsets.fromLTRB(14, metricsPaddingV, 14, metricsPaddingV * 0.8),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                            ),
                            boxShadow: isDark
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : StepTrackerColors.softCardShadow,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Telemetry Header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.tune_rounded,
                                        size: 15,
                                        color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Physical Telemetry',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'Outfit',
                                          color: isDark ? const Color(0xFFCBD5E1) : StepTrackerColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 11,
                                        color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Tap value to edit',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),

                              // Age (Calories Theme: Orange / Peach)
                              _buildCompactMetricSlider(
                                icon: Icons.cake_outlined,
                                label: 'Age',
                                displayValue: '$_age yrs',
                                value: _age.toDouble(),
                                min: 10,
                                max: 100,
                                divisions: 90,
                                accentColor: StepTrackerColors.caloriesOrange,
                                accentBg: isDark ? const Color(0xFF2A180E) : StepTrackerColors.caloriesPeach,
                                isDark: isDark,
                                verticalPadding: sliderPaddingV,
                                sliderHeight: sliderHeight,
                                iconSize: iconSize,
                                onChanged: (v) => setState(() => _age = v.toInt()),
                                onTapValue: () => _showManualInputDialog(
                                  title: 'Age',
                                  currentValue: _age,
                                  min: 10,
                                  max: 100,
                                  accentColor: StepTrackerColors.caloriesOrange,
                                  isInt: true,
                                  onSave: (v) => setState(() => _age = v.toInt()),
                                ),
                              ),

                              // Height (Distance Theme: Blue / Light Blue)
                              _buildCompactMetricSlider(
                                icon: Icons.height_rounded,
                                label: 'Height',
                                displayValue: '${_height.toStringAsFixed(0)} cm',
                                value: _height,
                                min: 120,
                                max: 220,
                                divisions: 100,
                                accentColor: StepTrackerColors.distanceBlue,
                                accentBg: isDark ? const Color(0xFF0E1D2D) : StepTrackerColors.distanceBlueLight,
                                isDark: isDark,
                                verticalPadding: sliderPaddingV,
                                sliderHeight: sliderHeight,
                                iconSize: iconSize,
                                onChanged: (v) => setState(() => _height = v),
                                onTapValue: () => _showManualInputDialog(
                                  title: 'Height (cm)',
                                  currentValue: _height,
                                  min: 120,
                                  max: 220,
                                  accentColor: StepTrackerColors.distanceBlue,
                                  onSave: (v) => setState(() => _height = v.toDouble()),
                                ),
                              ),

                              // Weight (Calories Theme: Orange / Peach)
                              _buildCompactMetricSlider(
                                icon: Icons.monitor_weight_outlined,
                                label: 'Weight',
                                displayValue: '${_weight.toStringAsFixed(1)} kg',
                                value: _weight,
                                min: 40,
                                max: 150,
                                divisions: 110,
                                accentColor: StepTrackerColors.caloriesOrange,
                                accentBg: isDark ? const Color(0xFF2A180E) : StepTrackerColors.caloriesPeach,
                                isDark: isDark,
                                verticalPadding: sliderPaddingV,
                                sliderHeight: sliderHeight,
                                iconSize: iconSize,
                                onChanged: (v) => setState(() => _weight = v),
                                onTapValue: () => _showManualInputDialog(
                                  title: 'Weight (kg)',
                                  currentValue: _weight,
                                  min: 40,
                                  max: 150,
                                  accentColor: StepTrackerColors.caloriesOrange,
                                  onSave: (v) => setState(() => _weight = v.toDouble()),
                                ),
                              ),

                              // Step Length (Distance Theme: Blue / Light Blue)
                              _buildCompactMetricSlider(
                                icon: Icons.straighten_rounded,
                                label: 'Step Length',
                                displayValue: '${_stepLength.toStringAsFixed(1)} cm',
                                value: _stepLength,
                                min: 40,
                                max: 100,
                                divisions: 60,
                                accentColor: StepTrackerColors.distanceBlue,
                                accentBg: isDark ? const Color(0xFF0E1D2D) : StepTrackerColors.distanceBlueLight,
                                isDark: isDark,
                                verticalPadding: sliderPaddingV,
                                sliderHeight: sliderHeight,
                                iconSize: iconSize,
                                onChanged: (v) => setState(() => _stepLength = v),
                                onTapValue: () => _showManualInputDialog(
                                  title: 'Step Length (cm)',
                                  currentValue: _stepLength,
                                  min: 40,
                                  max: 100,
                                  accentColor: StepTrackerColors.distanceBlue,
                                  onSave: (v) => setState(() => _stepLength = v.toDouble()),
                                ),
                              ),

                              // Daily Step Goal (Active Time Theme: Green / Mint)
                              _buildCompactMetricSlider(
                                icon: Icons.flag_outlined,
                                label: 'Daily Step Goal',
                                displayValue: '${_dailyGoal.toInt()} steps',
                                value: _dailyGoal,
                                min: 2000,
                                max: 20000,
                                divisions: 18,
                                accentColor: StepTrackerColors.activeTimeGreen,
                                accentBg: isDark ? const Color(0xFF0E2A18) : StepTrackerColors.activeTimeGreenLight,
                                isDark: isDark,
                                verticalPadding: sliderPaddingV,
                                sliderHeight: sliderHeight,
                                iconSize: iconSize,
                                onChanged: (v) => setState(() => _dailyGoal = v),
                                onTapValue: () => _showManualInputDialog(
                                  title: 'Daily Step Goal',
                                  currentValue: _dailyGoal,
                                  min: 2000,
                                  max: 50000,
                                  accentColor: StepTrackerColors.activeTimeGreen,
                                  isInt: true,
                                  onSave: (v) => setState(() => _dailyGoal = v.toDouble()),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: gapMetricsToButton),

                        // ── 5. CTA Button (Complete Setup) ───────────────
                        SizedBox(
                          width: double.infinity,
                          height: buttonHeight,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: Colors.transparent,
                            ),
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00C9A7),
                                    Color(0xFF0EA5E9),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: StepTrackerColors.buttonGlowShadow,
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.2,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Complete Setup',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Outfit',
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 18,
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCompactMetricSlider({
    required IconData icon,
    required String label,
    required String displayValue,
    required double value,
    required double min,
    required double max,
    required Color accentColor,
    required Color accentBg,
    int? divisions,
    required ValueChanged<double> onChanged,
    required VoidCallback onTapValue,
    required bool isDark,
    required double verticalPadding,
    required double sliderHeight,
    required double iconSize,
  }) {
    final thumbRadius = (sliderHeight * 0.28).clamp(5.0, 7.5);
    final trackHeight = (sliderHeight * 0.16).clamp(2.5, 4.0);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: iconSize + 10,
                      height: iconSize + 10,
                      decoration: BoxDecoration(
                        color: accentBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: iconSize, color: accentColor),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onTapValue,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? accentColor.withValues(alpha: 0.4)
                          : accentColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          displayValue,
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 3.5),
                      Icon(
                        Icons.edit_rounded,
                        size: 11,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: sliderHeight,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: trackHeight,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: thumbRadius),
                overlayShape: RoundSliderOverlayShape(overlayRadius: thumbRadius * 1.8),
                activeTrackColor: accentColor,
                inactiveTrackColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                thumbColor: accentColor,
                overlayColor: accentColor.withValues(alpha: 0.15),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
