import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/profile_local_repository.dart';
import '../../domain/models/profile_models.dart';

final profileLocalRepositoryProvider = Provider<ProfileLocalRepository>((ref) {
  return ProfileLocalRepository();
});

class ProfileNotifier extends StateNotifier<UserProfileData> {
  final ProfileLocalRepository _repository;

  ProfileNotifier(this._repository) : super(_repository.getProfile());

  void updateDiagnostics({
    double? heightCm,
    double? weightKg,
    int? age,
    String? gender,
    int? dailyStepGoal,
  }) {
    state = state.copyWith(
      heightCm: heightCm,
      weightKg: weightKg,
      age: age,
      gender: gender,
      dailyStepGoal: dailyStepGoal,
    );
    _repository.saveProfile(state);
  }

  void updatePhoto(String? photoPath) {
    state = state.copyWith(photoPath: photoPath);
    _repository.saveProfile(state);
  }

  void updateInfo({
    String? name,
    String? email,
  }) {
    state = state.copyWith(
      name: name,
      email: email,
    );
    _repository.saveProfile(state);
  }

  void resetToDefault() {
    state = ProfileLocalRepository.defaultProfile;
    _repository.saveProfile(state);
  }
}

final userProfileControllerProvider =
    StateNotifierProvider<ProfileNotifier, UserProfileData>((ref) {
  final repo = ref.watch(profileLocalRepositoryProvider);
  return ProfileNotifier(repo);
});

/// Alias for userProfileControllerProvider
final profileControllerProvider = userProfileControllerProvider;

/// Shared provider exposing the user's daily step goal
final dailyStepGoalProvider = Provider<int>((ref) {
  return ref.watch(userProfileControllerProvider).dailyStepGoal;
});
