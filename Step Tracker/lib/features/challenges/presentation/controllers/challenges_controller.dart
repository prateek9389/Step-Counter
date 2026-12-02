import 'dart:math' as math;
import 'package:flutter/material.dart' hide StepState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/badge.dart';
import '../../../../models/reward_history.dart';
import '../../../../models/user_profile.dart';
import '../../../../models/walk_session.dart';
import '../../../../providers/profile_provider.dart';
import '../../../../providers/reward_provider.dart';
import '../../../../providers/step_provider.dart';
import '../../../../providers/walk_provider.dart';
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
  final Ref _ref;

  ChallengesNotifier(this.repository, this._ref)
      : super(
          ChallengesState(
            selectedTab: 'Live Challenges',
            userProgress: repository.getUserProgress(),
            dailyChallenge: repository.getDailyChallenge(),
            challenges: repository.getChallengeList(),
            achievements: repository.getAchievements(),
            rewards: repository.getRecentRewards(),
          ),
        ) {
    _bindRealData();
  }

  void _bindRealData() {
    _ref.listen<StepState>(
      stepProvider,
      (_, _) => _recomputeFromRealData(),
      fireImmediately: true,
    );
    _ref.listen<AsyncValue<UserProfile?>>(
      profileStreamProvider,
      (_, _) => _recomputeFromRealData(),
      fireImmediately: true,
    );
    _ref.listen<AsyncValue<List<WalkSession>>>(
      walkHistoryStreamProvider,
      (_, _) => _recomputeFromRealData(),
      fireImmediately: true,
    );
    _ref.listen<AsyncValue<List<RewardHistory>>>(
      rewardHistoryStreamProvider,
      (_, _) => _recomputeFromRealData(),
      fireImmediately: true,
    );
    _ref.listen<AsyncValue<List<BadgeModel>>>(
      userBadgesStreamProvider,
      (_, _) => _recomputeFromRealData(),
      fireImmediately: true,
    );
  }

  void _recomputeFromRealData() {
    final stepState = _ref.read(stepProvider);
    final remoteProfile = _ref.read(profileStreamProvider).value;
    final walks = _ref.read(walkHistoryStreamProvider).value ?? const [];
    final rewardsHistory =
        _ref.read(rewardHistoryStreamProvider).value ?? const [];
    final remoteBadges =
        _ref.read(userBadgesStreamProvider).value ?? const [];

    final todaySteps = stepState.todaySteps;
    final weeklyStepsTotal =
        stepState.weeklySteps.fold<int>(0, (sum, s) => sum + s);
    final streakDays =
        math.max(stepState.currentStreak, remoteProfile?.currentStreak ?? 0);

    // 1. Update Daily Challenge with real todaySteps
    final baseDaily = state.dailyChallenge;
    final dailyProgress = todaySteps.clamp(0, baseDaily.target);
    final updatedDaily = baseDaily.copyWith(
      progress: dailyProgress,
      isCompleted: baseDaily.isCompleted || dailyProgress >= baseDaily.target,
    );

    // 2. Update Weekly Walker & Consistency Pro with real weekly/streak numbers
    final updatedChallenges = state.challenges.map((c) {
      if (c.type == ChallengeType.weekly) {
        final p = math.max(weeklyStepsTotal, todaySteps).clamp(0, c.target).toInt();
        return c.copyWith(progress: p, isCompleted: c.isCompleted || p >= c.target);
      }
      if (c.type == ChallengeType.streak) {
        final p = streakDays.clamp(0, c.target).toInt();
        return c.copyWith(progress: p, isCompleted: c.isCompleted || p >= c.target);
      }
      return c;
    }).toList();

    // 3. Map real rewards history
    final mappedRewards = rewardsHistory.isNotEmpty
        ? rewardsHistory
            .map(
              (r) => ChallengeRewardItem(
                id: r.id,
                title: r.title,
                description: '+${r.coinsEarned} coins • +${r.xpEarned} XP',
                coinCost: r.coinsEarned,
                icon: Icons.emoji_events_rounded,
                isClaimed: true,
                claimedAt: r.timestamp,
              ),
            )
            .toList()
        : state.rewards;

    // 4. Evaluate real achievements against actual stats & walks
    final has5KmWalk = walks.any((w) => w.distanceKm >= 5.0 && w.route.isNotEmpty);
    final hasNightWalk = walks.any((w) => w.startTime.hour >= 20);
    final maxSingleDaySteps = stepState.weeklySteps.fold<int>(
      todaySteps,
      (prev, s) => s > prev ? s : prev,
    );

    final updatedAchievements = state.achievements.map((badge) {
      final remoteMatch =
          remoteBadges.where((rb) => rb.id == badge.id || rb.title == badge.title);
      bool unlocked = badge.isUnlocked ||
          (remoteMatch.isNotEmpty && remoteMatch.first.isUnlocked);

      if (badge.id == 'badge_01' && maxSingleDaySteps >= 1000) unlocked = true;
      if (badge.id == 'badge_02' && maxSingleDaySteps >= 10000) unlocked = true;
      if (badge.id == 'badge_03' && streakDays >= 7) unlocked = true;
      if (badge.id == 'badge_04' && weeklyStepsTotal >= 100000) unlocked = true;
      if (badge.id == 'badge_05' && has5KmWalk) unlocked = true;
      if (badge.id == 'badge_06' && hasNightWalk) unlocked = true;

      return AchievementBadge(
        id: badge.id,
        title: badge.title,
        description: badge.description,
        icon: badge.icon,
        isUnlocked: unlocked,
        unlockedAt: unlocked ? (badge.unlockedAt ?? DateTime.now()) : null,
      );
    }).toList();

    final unlockedBadgesCount =
        updatedAchievements.where((b) => b.isUnlocked).length;
    final completedCount = (updatedDaily.isCompleted ? 1 : 0) +
        updatedChallenges.where((c) => c.isCompleted).length;

    final level = remoteProfile?.level ?? state.userProgress.level;
    final targetXp =
        (100 * math.pow(1.5, math.max(0, level - 1))).round().toInt();
    final currentXp = remoteProfile?.xp ?? state.userProgress.currentXp;
    final coins = remoteProfile?.coins ?? state.userProgress.totalCoins;

    final nextProgress = state.userProgress.copyWith(
      level: level,
      currentXp: currentXp,
      targetXp: targetXp,
      totalCoins: coins,
      streakDays: streakDays,
      badgesCount: unlockedBadgesCount,
      completedChallengesCount:
          math.max(state.userProgress.completedChallengesCount, completedCount),
      rewardsCount: mappedRewards.length,
    );

    state = state.copyWith(
      userProgress: nextProgress,
      dailyChallenge: updatedDaily,
      challenges: updatedChallenges,
      achievements: updatedAchievements,
      rewards: mappedRewards,
    );
  }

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
  return ChallengesNotifier(repo, ref);
});
