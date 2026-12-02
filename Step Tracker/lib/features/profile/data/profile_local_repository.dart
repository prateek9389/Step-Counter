import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/profile_models.dart';

/// Persisted weight sample for real Weight History & BMI trends.
class WeightRecord {
  final DateTime date;
  final double weightKg;

  const WeightRecord({
    required this.date,
    required this.weightKg,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weightKg': weightKg,
      };

  factory WeightRecord.fromJson(Map<String, dynamic> json) => WeightRecord(
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70.0,
      );
}

/// Local repository persisting user profile attributes and weight history.
class ProfileLocalRepository {
  static const String _keyName = 'profile_name';
  static const String _keyEmail = 'profile_email';
  static const String _keyPhoto = 'profile_photo';
  static const String _keyLevel = 'profile_level';
  static const String _keyHeight = 'profile_height';
  static const String _keyWeight = 'profile_weight';
  static const String _keyAge = 'profile_age';
  static const String _keyGender = 'profile_gender';
  static const String _keyDailyGoal = 'profile_daily_step_goal';
  static const String _keyWeightHistory = 'profile_weight_history';

  final SharedPreferences? _prefs;

  ProfileLocalRepository([this._prefs]);

  /// Neutral initial profile used only before a real user signs in or sets diagnostics.
  static const UserProfileData defaultProfile = UserProfileData(
    name: 'Runner',
    email: '',
    level: 1,
    heightCm: 170.0,
    weightKg: 70.0,
    age: 25,
    gender: 'Other',
    dailyStepGoal: 10000,
  );

  UserProfileData getProfile() {
    if (_prefs == null) return defaultProfile;

    final name = _prefs.getString(_keyName) ?? defaultProfile.name;
    final email = _prefs.getString(_keyEmail) ?? defaultProfile.email;
    final photo = _prefs.getString(_keyPhoto);
    final level = _prefs.getInt(_keyLevel) ?? defaultProfile.level;
    final height = _prefs.getDouble(_keyHeight) ?? defaultProfile.heightCm;
    final weight = _prefs.getDouble(_keyWeight) ?? defaultProfile.weightKg;
    final age = _prefs.getInt(_keyAge) ?? defaultProfile.age;
    final gender = _prefs.getString(_keyGender) ?? defaultProfile.gender;
    final goal = _prefs.getInt(_keyDailyGoal) ?? defaultProfile.dailyStepGoal;

    return UserProfileData(
      name: name,
      email: email,
      photoPath: photo,
      level: level,
      heightCm: height,
      weightKg: weight,
      age: age,
      gender: gender,
      dailyStepGoal: goal,
    );
  }

  Future<void> saveProfile(UserProfileData profile) async {
    if (_prefs == null) return;

    await _prefs.setString(_keyName, profile.name);
    await _prefs.setString(_keyEmail, profile.email);
    if (profile.photoPath != null) {
      await _prefs.setString(_keyPhoto, profile.photoPath!);
    } else {
      await _prefs.remove(_keyPhoto);
    }
    await _prefs.setInt(_keyLevel, profile.level);
    await _prefs.setDouble(_keyHeight, profile.heightCm);
    await _prefs.setDouble(_keyWeight, profile.weightKg);
    await _prefs.setInt(_keyAge, profile.age);
    await _prefs.setString(_keyGender, profile.gender);
    await _prefs.setInt(_keyDailyGoal, profile.dailyStepGoal);
  }

  List<WeightRecord> getWeightHistory() {
    if (_prefs == null) return const [];
    final raw = _prefs.getString(_keyWeightHistory);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => WeightRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> recordWeight(double weightKg) async {
    if (_prefs == null || weightKg <= 0) return;
    final history = List<WeightRecord>.from(getWeightHistory());
    final now = DateTime.now();

    if (history.isNotEmpty) {
      final last = history.last;
      final sameDay = last.date.year == now.year &&
          last.date.month == now.month &&
          last.date.day == now.day;
      if (sameDay) {
        history[history.length - 1] = WeightRecord(date: now, weightKg: weightKg);
      } else {
        history.add(WeightRecord(date: now, weightKg: weightKg));
      }
    } else {
      history.add(WeightRecord(date: now, weightKg: weightKg));
    }

    // Keep up to 12 most recent entries
    final trimmed = history.length > 12
        ? history.sublist(history.length - 12)
        : history;
    await _prefs.setString(
      _keyWeightHistory,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }
}
