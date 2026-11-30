import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/profile_models.dart';

/// Local repository persisting user profile attributes with fallback defaults.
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

  final SharedPreferences? _prefs;

  ProfileLocalRepository([this._prefs]);

  /// Default profile matching the reference mockup
  static const UserProfileData defaultProfile = UserProfileData(
    name: 'Prateek Kumar',
    email: 'prateekkumar7120@gmail.com',
    level: 1,
    heightCm: 178.0,
    weightKg: 74.0,
    age: 26,
    gender: 'Male',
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
}
