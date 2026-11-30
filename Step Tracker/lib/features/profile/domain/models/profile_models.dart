/// Domain model for user profile information and physical diagnostics.
class UserProfileData {
  final String name;
  final String email;
  final String? photoPath;
  final int level;
  final double heightCm;
  final double weightKg;
  final int age;
  final String gender;
  final int dailyStepGoal;

  const UserProfileData({
    required this.name,
    required this.email,
    this.photoPath,
    this.level = 1,
    this.heightCm = 178.0,
    this.weightKg = 74.0,
    this.age = 26,
    this.gender = 'Male',
    this.dailyStepGoal = 10000,
  });

  int get dailyGoal => dailyStepGoal;

  /// Computed Body Mass Index (weight_kg / (height_m)^2)
  double get bmi {
    if (heightCm <= 0) return 0.0;
    final heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  /// Clinical BMI Category
  String get bmiCategory {
    final val = bmi;
    if (val < 18.5) return 'Underweight';
    if (val < 25.0) return 'Normal';
    if (val < 30.0) return 'Overweight';
    return 'Obese';
  }

  String get formattedHeight => '${heightCm.toInt()} cm';

  String get formattedWeight => '${weightKg.toStringAsFixed(1)} kg';

  String get formattedAgeGender => '$age y / $gender';

  String get formattedGoal {
    return dailyStepGoal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  String get formattedBmi => '${bmi.toStringAsFixed(1)} ($bmiCategory)';

  UserProfileData copyWith({
    String? name,
    String? email,
    String? photoPath,
    int? level,
    double? heightCm,
    double? weightKg,
    int? age,
    String? gender,
    int? dailyStepGoal,
  }) {
    return UserProfileData(
      name: name ?? this.name,
      email: email ?? this.email,
      photoPath: photoPath ?? this.photoPath,
      level: level ?? this.level,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
    );
  }
}
