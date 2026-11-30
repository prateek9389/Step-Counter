import 'package:flutter/material.dart';
import '../domain/models/challenge_models.dart';

/// Repository supplying challenges, user progress, badges, and rewards.
class ChallengesRepository {
  UserProgress getUserProgress() {
    return const UserProgress(
      level: 1,
      currentXp: 0,
      targetXp: 100,
      totalCoins: 0,
      streakDays: 0,
      badgesCount: 0,
      completedChallengesCount: 0,
      rewardsCount: 0,
    );
  }

  ChallengeItem getDailyChallenge() {
    return const ChallengeItem(
      id: 'daily_01',
      title: 'Daily Challenge',
      description: 'Walk 5,000 steps today',
      iconType: ChallengeIconType.bullseye,
      target: 5000,
      progress: 0,
      unit: 'steps',
      rewardCoins: 50,
      rewardXp: 35,
      type: ChallengeType.daily,
    );
  }

  List<ChallengeItem> getChallengeList() {
    return const [
      ChallengeItem(
        id: 'weekly_01',
        title: 'Weekly Walker',
        description: 'Walk 35,000 steps in 7 days',
        iconType: ChallengeIconType.calendar,
        target: 35000,
        progress: 0,
        unit: 'steps',
        rewardCoins: 300,
        rewardXp: 100,
        type: ChallengeType.weekly,
      ),
      ChallengeItem(
        id: 'streak_01',
        title: 'Consistency Pro',
        description: 'Maintain a 7-day walking streak',
        iconType: ChallengeIconType.flame,
        target: 7,
        progress: 0,
        unit: 'days',
        rewardCoins: 200,
        rewardXp: 75,
        type: ChallengeType.streak,
      ),
    ];
  }

  List<AchievementBadge> getAchievements() {
    return const [
      AchievementBadge(
        id: 'badge_01',
        title: 'First Step',
        description: 'Reach 1,000 steps in a single day',
        icon: Icons.directions_walk_rounded,
        isUnlocked: false,
      ),
      AchievementBadge(
        id: 'badge_02',
        title: '10K Champion',
        description: 'Hit 10,000 steps in one day',
        icon: Icons.military_tech_rounded,
        isUnlocked: false,
      ),
      AchievementBadge(
        id: 'badge_03',
        title: 'Week Warrior',
        description: 'Walk every day for 7 days in a row',
        icon: Icons.local_fire_department_rounded,
        isUnlocked: false,
      ),
      AchievementBadge(
        id: 'badge_04',
        title: 'Century Club',
        description: 'Accumulate 100,000 total steps',
        icon: Icons.emoji_events_rounded,
        isUnlocked: false,
      ),
      AchievementBadge(
        id: 'badge_05',
        title: 'Trailblazer',
        description: 'Record an outdoor GPS walk of 5+ km',
        icon: Icons.location_on_rounded,
        isUnlocked: false,
      ),
      AchievementBadge(
        id: 'badge_06',
        title: 'Night Owl',
        description: 'Log a walking activity after 8:00 PM',
        icon: Icons.nightlight_round,
        isUnlocked: false,
      ),
    ];
  }

  List<ChallengeRewardItem> getRecentRewards() {
    // Empty list initially per prompt specifications:
    // "Recent Rewards: a list of earned rewards with an empty state
    // 'No rewards yet. Complete a challenge to earn one!'"
    return const [];
  }
}
