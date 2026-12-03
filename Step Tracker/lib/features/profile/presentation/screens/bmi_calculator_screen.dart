import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../../../widgets/common/floating_page_header.dart';
import '../../domain/models/profile_models.dart';
import '../controllers/profile_controller.dart';
import '../widgets/bmi_spectrum_bar.dart';

/// Interactive BMI Calculator pre-filled from the user's real profile data.
/// Supports Metric (cm/kg) and Imperial (ft/in/lbs) units and saving back to profile.
class BmiCalculatorScreen extends ConsumerStatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  ConsumerState<BmiCalculatorScreen> createState() =>
      _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends ConsumerState<BmiCalculatorScreen> {
  static const List<String> _genders = ['Male', 'Female', 'Other'];
  static const double _kgToLbs = 2.2046226218;
  static const double _cmPerInch = 2.54;

  bool _isMetric = true;
  late double _heightCm;
  late double _weightKg;
  late int _age;
  late String _gender;

  late final TextEditingController _heightController;
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileControllerProvider);
    _heightCm = profile.heightCm.clamp(100.0, 230.0);
    _weightKg = profile.weightKg.clamp(30.0, 220.0);
    _age = profile.age.clamp(5, 120);
    _gender = _genders.contains(profile.gender) ? profile.gender : 'Other';
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _syncControllers();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _syncControllers() {
    _heightController.text = _isMetric
        ? _heightCm.round().toString()
        : (_heightCm / _cmPerInch).toStringAsFixed(1);
    _weightController.text = _isMetric
        ? _weightKg.toStringAsFixed(1)
        : (_weightKg * _kgToLbs).toStringAsFixed(1);
  }

  void _setUnitMode(bool metric) {
    if (_isMetric == metric) return;
    setState(() {
      _isMetric = metric;
      _syncControllers();
    });
  }

  void _updateHeightCm(double nextCm, {bool syncText = true}) {
    setState(() {
      _heightCm = nextCm.clamp(100.0, 230.0);
      if (syncText) _syncControllers();
    });
  }

  void _updateWeightKg(double nextKg, {bool syncText = true}) {
    setState(() {
      _weightKg = nextKg.clamp(30.0, 220.0);
      if (syncText) _syncControllers();
    });
  }

  void _resetToProfile() {
    final profile = ref.read(userProfileControllerProvider);
    setState(() {
      _heightCm = profile.heightCm.clamp(100.0, 230.0);
      _weightKg = profile.weightKg.clamp(30.0, 220.0);
      _age = profile.age.clamp(5, 120);
      _gender = _genders.contains(profile.gender) ? profile.gender : 'Other';
      _syncControllers();
    });
  }

  void _saveToProfile() {
    ref.read(userProfileControllerProvider.notifier).updateDiagnostics(
          heightCm: _heightCm,
          weightKg: _weightKg,
          age: _age,
          gender: _gender,
        );
    final bmi = UserProfileData.calculateBmi(
      weightKg: _weightKg,
      heightCm: _heightCm,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved BMI ${bmi.toStringAsFixed(1)} to your profile & weight history',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatWeightDisplay(double kg) {
    return _isMetric
        ? '${kg.toStringAsFixed(1)} kg'
        : '${(kg * _kgToLbs).toStringAsFixed(1)} lbs';
  }

  ({int feet, int inches}) _imperialFeetInches() {
    final totalInches = (_heightCm / _cmPerInch).round();
    return (feet: totalInches ~/ 12, inches: totalInches % 12);
  }

  String _healthyStatusText(
    double bmi,
    ({double minKg, double maxKg}) healthyRange,
  ) {
    if (bmi < 18.5) {
      final diffKg = healthyRange.minKg - _weightKg;
      return '${_formatWeightDisplay(diffKg)} below healthy weight range';
    }
    if (bmi > 24.9) {
      final diffKg = _weightKg - healthyRange.maxKg;
      return '${_formatWeightDisplay(diffKg)} above healthy weight range';
    }
    return 'Within healthy weight range';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bmi = UserProfileData.calculateBmi(
      weightKg: _weightKg,
      heightCm: _heightCm,
    );
    final category = UserProfileData.categoryForBmi(bmi);
    final healthyRange = UserProfileData.healthyWeightRangeKg(_heightCm);
    final categoryAccent = BmiSpectrumBar.categoryColor(bmi, colors, isDark);

    return Scaffold(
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
          child: FloatingScrollHeaderLayout(
            headerHeight: 68,
            header: const SubPageHeader(
              title: 'BMI Calculator',
              subtitle: 'Calculate body mass index & healthy range',
            ),
            bodyBuilder: (context, topInset) => CustomScrollView(
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: topInset)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Unit Toggle (Metric / Imperial)
                        _buildUnitToggle(colors),
                        const SizedBox(height: 16),

                        // Live Calculated BMI Result Card
                        _buildResultCard(
                          colors: colors,
                          bmi: bmi,
                          category: category,
                          categoryAccent: categoryAccent,
                          healthyRange: healthyRange,
                        ),
                        const SizedBox(height: 16),

                        // Height & Weight Controls
                        _buildHeightCard(colors, isDark),
                        const SizedBox(height: 12),
                        _buildWeightCard(colors, isDark),
                        const SizedBox(height: 12),

                        // Age & Gender Card
                        _buildDemographicsCard(colors, isDark),
                        const SizedBox(height: 18),

                        // Actions: Save to Profile & Reset
                        _buildActionButtons(colors, isDark),
                        const SizedBox(height: 18),

                        // BMI Reference Guide
                        _buildCategoryGuideCard(colors, isDark, category),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnitToggle(AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.periodSelectorBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
      ),
      child: Row(
        children: [
          _buildUnitTab(
            label: 'Metric (cm / kg)',
            selected: _isMetric,
            onTap: () => _setUnitMode(true),
            colors: colors,
          ),
          _buildUnitTab(
            label: 'Imperial (ft / lbs)',
            selected: !_isMetric,
            onTap: () => _setUnitMode(false),
            colors: colors,
          ),
        ],
      ),
    );
  }

  Widget _buildUnitTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required AppColorsExtension colors,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? colors.periodSelectedBg : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected
                      ? colors.periodSelectedText
                      : colors.periodUnselectedText,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard({
    required AppColorsExtension colors,
    required double bmi,
    required String category,
    required Color categoryAccent,
    required ({double minKg, double maxKg}) healthyRange,
  }) {
    final rangeStr =
        '${_formatWeightDisplay(healthyRange.minKg)} – ${_formatWeightDisplay(healthyRange.maxKg)}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: colors.thisWeekGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Calculated BMI',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.thisWeekTextSecondary,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: categoryAccent.withValues(alpha: 0.7),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      category,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colors.thisWeekTextPrimary,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              bmi.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: colors.thisWeekTextPrimary,
                fontFamily: 'Outfit',
                letterSpacing: -0.6,
              ),
            ),
          ),
          const SizedBox(height: 10),
          BmiSpectrumBar(bmi: bmi, onDarkSurface: true),
          const SizedBox(height: 12),
          Text(
            'Healthy range: $rangeStr',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: colors.thisWeekTextPrimary,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _healthyStatusText(bmi, healthyRange),
            style: TextStyle(
              fontSize: 12,
              color: colors.thisWeekTextSecondary,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeightCard(AppColorsExtension colors, bool isDark) {
    final imperial = _imperialFeetInches();
    final valueDisplay = _isMetric
        ? '${_heightCm.round()} cm'
        : "${imperial.feet}' ${imperial.inches}\"";

    return _buildMetricSliderCard(
      colors: colors,
      isDark: isDark,
      title: 'Height',
      icon: Icons.height_rounded,
      accentColor: colors.profileDiagnosticHeightAccent,
      displayValue: valueDisplay,
      sliderValue: _heightCm,
      min: 100.0,
      max: 230.0,
      onSliderChanged: _updateHeightCm,
      onDecrement: () => _updateHeightCm(
        _isMetric ? _heightCm - 1.0 : _heightCm - _cmPerInch,
      ),
      onIncrement: () => _updateHeightCm(
        _isMetric ? _heightCm + 1.0 : _heightCm + _cmPerInch,
      ),
      bottomWidget: _isMetric
          ? _buildNumericInputRow(
              label: 'Height (cm)',
              controller: _heightController,
              colors: colors,
              onSubmitted: (val) {
                final parsed = double.tryParse(val);
                if (parsed != null) {
                  _updateHeightCm(parsed, syncText: false);
                }
              },
            )
          : _buildNumericInputRow(
              label: 'Total Inches',
              controller: _heightController,
              colors: colors,
              onSubmitted: (val) {
                final parsed = double.tryParse(val);
                if (parsed != null) {
                  _updateHeightCm(parsed * _cmPerInch, syncText: false);
                }
              },
            ),
    );
  }

  Widget _buildWeightCard(AppColorsExtension colors, bool isDark) {
    final weightDisplay = _formatWeightDisplay(_weightKg);
    return _buildMetricSliderCard(
      colors: colors,
      isDark: isDark,
      title: 'Weight',
      icon: Icons.monitor_weight_rounded,
      accentColor: colors.profileDiagnosticWeightAccent,
      displayValue: weightDisplay,
      sliderValue: _weightKg,
      min: 30.0,
      max: 220.0,
      onSliderChanged: _updateWeightKg,
      onDecrement: () => _updateWeightKg(
        _isMetric ? _weightKg - 0.5 : _weightKg - (1.0 / _kgToLbs),
      ),
      onIncrement: () => _updateWeightKg(
        _isMetric ? _weightKg + 0.5 : _weightKg + (1.0 / _kgToLbs),
      ),
      bottomWidget: _buildNumericInputRow(
        label: _isMetric ? 'Weight (kg)' : 'Weight (lbs)',
        controller: _weightController,
        colors: colors,
        onSubmitted: (val) {
          final parsed = double.tryParse(val);
          if (parsed != null) {
            _updateWeightKg(
              _isMetric ? parsed : parsed / _kgToLbs,
              syncText: false,
            );
          }
        },
      ),
    );
  }

  Widget _buildMetricSliderCard({
    required AppColorsExtension colors,
    required bool isDark,
    required String title,
    required IconData icon,
    required Color accentColor,
    required String displayValue,
    required double sliderValue,
    required double min,
    required double max,
    required ValueChanged<double> onSliderChanged,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required Widget bottomWidget,
  }) {
    final activeSliderColor =
        isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildStepperControls(
                displayValue: displayValue,
                onDecrement: onDecrement,
                onIncrement: onIncrement,
                colors: colors,
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: activeSliderColor,
              inactiveTrackColor: colors.softGreenFill,
              thumbColor: activeSliderColor,
              overlayColor: activeSliderColor.withValues(alpha: 0.14),
            ),
            child: Slider(
              value: sliderValue.clamp(min, max),
              min: min,
              max: max,
              onChanged: onSliderChanged,
            ),
          ),
          bottomWidget,
        ],
      ),
    );
  }

  Widget _buildStepperControls({
    required String displayValue,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required AppColorsExtension colors,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildStepCircleBtn(
          icon: Icons.remove_rounded,
          onTap: onDecrement,
          colors: colors,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52, maxWidth: 92),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                displayValue,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ),
        ),
        _buildStepCircleBtn(
          icon: Icons.add_rounded,
          onTap: onIncrement,
          colors: colors,
        ),
      ],
    );
  }

  Widget _buildStepCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
    required AppColorsExtension colors,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: colors.softGreenFill,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: colors.circleButtonIcon),
      ),
    );
  }

  Widget _buildNumericInputRow({
    required String label,
    required TextEditingController controller,
    required AppColorsExtension colors,
    required ValueChanged<String> onSubmitted,
  }) {
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: onSubmitted,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
          fontFamily: 'Inter',
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 12,
            color: colors.textSecondary,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          filled: true,
          fillColor: colors.softGreenFill.withValues(alpha: 0.45),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colors.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colors.cardBorder),
          ),
        ),
      ),
    );
  }

  Widget _buildDemographicsCard(AppColorsExtension colors, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 19,
                color: colors.profileDiagnosticAgeGenderAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Age',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildStepperControls(
                displayValue: '$_age yrs',
                onDecrement: () => setState(() => _age = (_age - 1).clamp(5, 120)),
                onIncrement: () => setState(() => _age = (_age + 1).clamp(5, 120)),
                colors: colors,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _genders.map((g) {
              final selected = _gender == g;
              return ChoiceChip(
                label: Text(
                  g,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected
                        ? colors.periodSelectedText
                        : colors.textPrimary,
                    fontFamily: 'Inter',
                  ),
                ),
                selected: selected,
                onSelected: (_) => setState(() => _gender = g),
                selectedColor: colors.periodSelectedBg,
                backgroundColor: colors.softGreenFill,
                side: BorderSide(
                  color: selected ? colors.periodSelectedBg : colors.cardBorder,
                ),
                showCheckmark: false,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(AppColorsExtension colors, bool isDark) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            onPressed: _resetToProfile,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: colors.cardBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Reset',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 5,
          child: ElevatedButton.icon(
            onPressed: _saveToProfile,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Save to Profile',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                ),
              ),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              backgroundColor:
                  isDark ? colors.limeAccent : colors.primaryDarkGreenStart,
              foregroundColor: isDark ? const Color(0xFF07130D) : Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGuideCard(
    AppColorsExtension colors,
    bool isDark,
    String activeCategory,
  ) {
    const bands = [
      ('Underweight', '< 18.5', Color(0xFF38BDF8)),
      ('Normal', '18.5 – 24.9', Color(0xFF22C55E)),
      ('Overweight', '25.0 – 29.9', Color(0xFFF59E0B)),
      ('Obese', '≥ 30.0', Color(0xFFEF4444)),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BMI Categories Guide',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontFamily: 'Outfit',
            ),
          ),
          const SizedBox(height: 10),
          ...bands.map((band) {
            final isActive = band.$1 == activeCategory;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? band.$3.withValues(alpha: isDark ? 0.18 : 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isActive
                    ? Border.all(color: band.$3.withValues(alpha: 0.5))
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: band.$3,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      band.$1,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isActive ? FontWeight.bold : FontWeight.w500,
                        color: colors.textPrimary,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  Text(
                    band.$2,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? colors.textPrimary : colors.textSecondary,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
