import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/user_profile.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/profile_provider.dart';
import '../../data/profile_local_repository.dart';
import '../../domain/models/profile_models.dart';

final profileLocalRepositoryProvider = Provider<ProfileLocalRepository>((ref) {
  return ProfileLocalRepository();
});

class ProfileNotifier extends StateNotifier<UserProfileData> {
  final ProfileLocalRepository _repository;
  final Ref _ref;

  ProfileNotifier(this._repository, this._ref)
      : super(_repository.getProfile()) {
    _bindRealUserData();
  }

  void _bindRealUserData() {
    // React to real Firebase Auth user & Firestore profile stream whenever available.
    try {
      _ref.listen<AsyncValue<UserProfile?>>(
        profileStreamProvider,
        (prev, next) {
          final remote = next.value;
          if (remote != null) {
            _applyRemoteProfile(remote);
          }
        },
        fireImmediately: true,
      );

      final authUser = _ref.read(currentUserProvider);
      if (authUser != null) {
        final fallbackName = (authUser.displayName?.trim().isNotEmpty ?? false)
            ? authUser.displayName!.trim()
            : state.name;
        final fallbackEmail = authUser.email?.trim().isNotEmpty == true
            ? authUser.email!.trim()
            : state.email;
        final fallbackPhoto = (state.photoPath == null &&
                (authUser.photoURL?.trim().isNotEmpty ?? false))
            ? authUser.photoURL
            : state.photoPath;
        if (fallbackName != state.name ||
            fallbackEmail != state.email ||
            fallbackPhoto != state.photoPath) {
          state = state.copyWith(
            name: fallbackName,
            email: fallbackEmail,
            photoPath: fallbackPhoto,
          );
          _repository.saveProfile(state);
        }
      }
    } catch (_) {
      // Safe fallback in unit/widget tests without Firebase initialized.
    }
  }

  void _applyRemoteProfile(UserProfile remote) {
    final nextName = remote.name.trim().isNotEmpty
        ? remote.name.trim()
        : (state.name.isNotEmpty ? state.name : 'Runner');
    final nextEmail = remote.email.trim().isNotEmpty
        ? remote.email.trim()
        : state.email;
    final nextPhoto =
        remote.photoUrl.trim().isNotEmpty ? remote.photoUrl : state.photoPath;

    state = state.copyWith(
      name: nextName,
      email: nextEmail,
      photoPath: nextPhoto,
      level: remote.level > 0 ? remote.level : state.level,
      heightCm: remote.height > 0 ? remote.height : state.heightCm,
      weightKg: remote.weight > 0 ? remote.weight : state.weightKg,
      age: remote.age > 0 ? remote.age : state.age,
      gender: remote.gender.trim().isNotEmpty ? remote.gender : state.gender,
      dailyStepGoal: remote.dailyGoal > 0 ? remote.dailyGoal : state.dailyStepGoal,
    );
    _repository.saveProfile(state);
    _repository.recordWeight(state.weightKg);
  }

  Future<void> _syncToFirestore(UserProfileData updated) async {
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) return;
      final existing = _ref.read(profileStreamProvider).value;
      final firestoreProfile = existing != null
          ? existing.copyWith(
              name: updated.name,
              email: updated.email,
              photoUrl: updated.photoPath ?? existing.photoUrl,
              height: updated.heightCm,
              weight: updated.weightKg,
              age: updated.age,
              gender: updated.gender,
              dailyGoal: updated.dailyStepGoal,
              level: updated.level,
              lastLogin: DateTime.now(),
            )
          : UserProfile(
              uid: user.uid,
              name: updated.name,
              email: updated.email,
              photoUrl: updated.photoPath ?? '',
              height: updated.heightCm,
              weight: updated.weightKg,
              age: updated.age,
              gender: updated.gender,
              dailyGoal: updated.dailyStepGoal,
              stepLength: 72.0,
              createdAt: DateTime.now(),
              lastLogin: DateTime.now(),
              level: updated.level,
            );
      await _ref.read(profileRepositoryProvider).saveProfile(firestoreProfile);
    } catch (_) {
      // Offline / uninitialized Firebase safe fallback
    }
  }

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
    if (weightKg != null) {
      _repository.recordWeight(weightKg);
    }
    _syncToFirestore(state);
  }

  void updatePhoto(String? photoPath) {
    state = UserProfileData(
      name: state.name,
      email: state.email,
      photoPath: photoPath,
      level: state.level,
      heightCm: state.heightCm,
      weightKg: state.weightKg,
      age: state.age,
      gender: state.gender,
      dailyStepGoal: state.dailyStepGoal,
    );
    _repository.saveProfile(state);
    _syncToFirestore(state);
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
    _syncToFirestore(state);
  }

  void resetToDefault() {
    state = ProfileLocalRepository.defaultProfile;
    _repository.saveProfile(state);
  }
}

final userProfileControllerProvider =
    StateNotifierProvider<ProfileNotifier, UserProfileData>((ref) {
  final repo = ref.watch(profileLocalRepositoryProvider);
  return ProfileNotifier(repo, ref);
});

/// Alias for userProfileControllerProvider
final profileControllerProvider = userProfileControllerProvider;

/// Shared provider exposing the user's daily step goal
final dailyStepGoalProvider = Provider<int>((ref) {
  return ref.watch(userProfileControllerProvider).dailyStepGoal;
});

/// Real persisted weight history entries anchored on current profile weight.
final weightHistoryProvider = Provider<List<WeightRecord>>((ref) {
  final repo = ref.watch(profileLocalRepositoryProvider);
  final profile = ref.watch(userProfileControllerProvider);
  final records = repo.getWeightHistory();
  if (records.isEmpty) {
    return [WeightRecord(date: DateTime.now(), weightKg: profile.weightKg)];
  }
  return records;
});
