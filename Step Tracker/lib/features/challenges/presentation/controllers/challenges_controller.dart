import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/challenges_repository.dart';
import '../../domain/models/challenge_models.dart';

final challengesRepositoryProvider = Provider<ChallengesRepository>((ref) {
  return ChallengesRepository();
});

class ChallengesState {
  final String selectedTab;
  final UserProgress userProgress;
  final ChallengeItem dailyChallenge;
  final List<ChallengeItem> challenges;
  final List<AchievementBadge> achievements;
  final List<ChallengeRewardItem> rewards;
  final ChallengeItem? celebrationChallenge;

  const ChallengesState({
    required this.selectedTab,
    required this.userProgress,
    required this.dailyChallenge,
    required this.challenges,
    required this.achievements,
    required this.rewards,
    this.celebrationChallenge,
  });

  ChallengesState copyWith({
    String? selectedTab,
    UserProgress? userProgress,
    ChallengeItem? dailyChallenge,
    List<ChallengeItem>? challenges,
    List<AchievementBadge>? achievements,
    List<ChallengeRewardItem>? rewards,
    ChallengeItem? celebrationChallenge,
    bool clearCelebration = false,
  }) {
    return ChallengesState(
      selectedTab: selectedTab ?? this.selectedTab,
      userProgress: userProgress ?? this.userProgress,
      dailyChallenge: dailyChallenge ?? this.dailyChallenge,
      challenges: challenges ?? this.challenges,
      achievements: achievements ?? this.achievements,
      rewards: rewards ?? this.rewards,
      celebrationChallenge: clearCelebration
          ? null
          : (celebrationChallenge ?? this.celebrationChallenge),
    );
  }
}

class ChallengesNotifier extends StateNotifier<ChallengesState> {
  final ChallengesRepository repository;

  ChallengesNotifier(this.repository)
      : super(
          ChallengesState(
            selectedTab: 'Live Challenges',
            userProgress: repository.getUserProgress(),
            dailyChallenge: repository.getDailyChallenge(),
            challenges: repository.getChallengeList(),
            achievements: repository.getAchievements(),
            rewards: repository.getRecentRewards(),
          ),
        );

  void selectTab(String tab) {
    state = state.copyWith(selectedTab: tab);
  }

  /// Synchronize real step data with the Daily Challenge.
  void syncTodaySteps(int todaySteps) {
    final daily = state.dailyChallenge;
    if (daily.isCompleted) return;

    final newProgress = todaySteps.clamp(0, daily.target);
    final isNowComplete = newProgress >= daily.target;

    final updatedDaily = daily.copyWith(
      progress: newProgress,
      isCompleted: isNowComplete,
    );

    if (isNowComplete) {
      _applyReward(
        updatedDaily.rewardCoins,
        updatedDaily.rewardXp,
        completedChallenge: updatedDaily,
      );
    } else {
      state = state.copyWith(dailyChallenge: updatedDaily);
    }
  }

  /// Manually complete a challenge (e.g., from tap or test action).
  void completeChallenge(String id) {
    if (state.dailyChallenge.id == id && !state.dailyChallenge.isCompleted) {
      final updatedDaily = state.dailyChallenge.copyWith(
        progress: state.dailyChallenge.target,
        isCompleted: true,
      );
      _applyReward(
        updatedDaily.rewardCoins,
        updatedDaily.rewardXp,
        completedChallenge: updatedDaily,
      );
      return;
    }

    final index = state.challenges.indexWhere((c) => c.id == id);
    if (index != -1 && !state.challenges[index].isCompleted) {
      final target = state.challenges[index];
      final updated = target.copyWith(
        progress: target.target,
        isCompleted: true,
      );

      final newList = List<ChallengeItem>.from(state.challenges);
      newList[index] = updated;

      _applyReward(
        target.rewardCoins,
        target.rewardXp,
        completedChallenge: updated,
        updatedChallenges: newList,
      );
    }
  }

  void _applyReward(
    int coins,
    int xp, {
    ChallengeItem? completedChallenge,
    List<ChallengeItem>? updatedChallenges,
  }) {
    var up = state.userProgress;
    var newXp = up.currentXp + xp;
    var newLevel = up.level;
    var newTargetXp = up.targetXp;

    while (newXp >= newTargetXp) {
      newXp -= newTargetXp;
      newLevel += 1;
      newTargetXp = (newTargetXp * 1.5).round();
    }

    final newProgress = up.copyWith(
      level: newLevel,
      currentXp: newXp,
      targetXp: newTargetXp,
      totalCoins: up.totalCoins + coins,
      completedChallengesCount: up.completedChallengesCount + 1,
    );

    state = state.copyWith(
      userProgress: newProgress,
      dailyChallenge: completedChallenge?.id == state.dailyChallenge.id
          ? completedChallenge
          : state.dailyChallenge,
      challenges: updatedChallenges ?? state.challenges,
      celebrationChallenge: completedChallenge,
    );
  }

  void clearCelebration() {
    state = state.copyWith(clearCelebration: true);
  }
}

final challengesControllerProvider =
    StateNotifierProvider<ChallengesNotifier, ChallengesState>((ref) {
  final repo = ref.watch(challengesRepositoryProvider);
  return ChallengesNotifier(repo);
});
