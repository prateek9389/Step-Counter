import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors_extension.dart';
import '../../domain/models/profile_models.dart';

/// Modal bottom sheet allowing users to edit physical diagnostics:
/// height, weight, age, gender, and daily step goal.
class EditDiagnosticsSheet extends StatefulWidget {
  final UserProfileData profile;
  final void Function({
    required double heightCm,
    required double weightKg,
    required int age,
    required String gender,
    required int dailyStepGoal,
  }) onSave;

  const EditDiagnosticsSheet({
    super.key,
    required this.profile,
    required this.onSave,
  });

  @override
  State<EditDiagnosticsSheet> createState() => _EditDiagnosticsSheetState();
}

class _EditDiagnosticsSheetState extends State<EditDiagnosticsSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _ageController;
  late TextEditingController _goalController;
  late String _selectedGender;

  static const List<String> _genderOptions = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _heightController = TextEditingController(
      text: widget.profile.heightCm.toInt().toString(),
    );
    _weightController = TextEditingController(
      text: widget.profile.weightKg.toStringAsFixed(1),
    );
    _ageController = TextEditingController(
      text: widget.profile.age.toString(),
    );
    _goalController = TextEditingController(
      text: widget.profile.dailyStepGoal.toString(),
    );
    _selectedGender = widget.profile.gender;
    if (!_genderOptions.contains(_selectedGender)) {
      _selectedGender = 'Male';
    }
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final height = double.tryParse(_heightController.text) ?? widget.profile.heightCm;
      final weight = double.tryParse(_weightController.text) ?? widget.profile.weightKg;
      final age = int.tryParse(_ageController.text) ?? widget.profile.age;
      final goal = int.tryParse(_goalController.text) ?? widget.profile.dailyStepGoal;

      widget.onSave(
        heightCm: height,
        weightKg: weight,
        age: age,
        gender: _selectedGender,
        dailyStepGoal: goal,
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top drag bar indicator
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

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Edit Diagnostics',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                          fontFamily: 'Outfit',
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Height & Weight Fields in a Row
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Height (cm)',
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      colors: colors,
                      validator: (val) {
                        final v = double.tryParse(val ?? '');
                        if (v == null || v < 50 || v > 260) {
                          return 'Enter 50-260';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildTextField(
                      label: 'Weight (kg)',
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      colors: colors,
                      validator: (val) {
                        final v = double.tryParse(val ?? '');
                        if (v == null || v < 20 || v > 300) {
                          return 'Enter 20-300';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Age & Gender in a Row
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Age',
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      colors: colors,
                      validator: (val) {
                        final v = int.tryParse(val ?? '');
                        if (v == null || v < 5 || v > 120) {
                          return 'Enter 5-120';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildGenderDropdown(colors),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Daily Step Goal Field
              _buildTextField(
                label: 'Daily Step Goal (steps)',
                controller: _goalController,
                keyboardType: TextInputType.number,
                colors: colors,
                validator: (val) {
                  final v = int.tryParse(val ?? '');
                  if (v == null || v < 1000 || v > 100000) {
                    return 'Enter 1,000 - 100,000';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.limeAccent,
                    foregroundColor:
                        isDark ? const Color(0xFF07130D) : const Color(0xFF0B2A17),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Save Diagnostics',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? const Color(0xFF07130D)
                          : const Color(0xFF0B2A17),
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    required AppColorsExtension colors,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
            fontFamily: 'Outfit',
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: colors.statTileBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.limeAccent, width: 1.5),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildGenderDropdown(AppColorsExtension colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedGender,
          items: _genderOptions.map((g) {
            return DropdownMenuItem(
              value: g,
              child: Text(
                g,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontFamily: 'Outfit',
                ),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _selectedGender = val;
              });
            }
          },
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: colors.statTileBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colors.limeAccent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
