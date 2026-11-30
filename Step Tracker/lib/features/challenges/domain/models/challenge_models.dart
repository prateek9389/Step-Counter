import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ChallengeType { daily, weekly, streak }

enum ChallengeIconType { bullseye, calendar, flame, trophy }

/// User progress data for the XP & Coins overview card.
class UserProgress {
  final int level;
  final int currentXp;
  final int targetXp;
  final int totalCoins;
  final int streakDays;
  final int badgesCount;
  final int completedChallengesCount;
  final int rewardsCount;

  const UserProgress({
    this.level = 1,
    this.currentXp = 0,
    this.targetXp = 100,
    this.totalCoins = 0,
    this.streakDays = 0,
    this.badgesCount = 0,
    this.completedChallengesCount = 0,
    this.rewardsCount = 0,
  });

  double get xpProgressFraction =>
      targetXp > 0 ? (currentXp / targetXp).clamp(0.0, 1.0) : 0.0;

  UserProgress copyWith({
    int? level,
    int? currentXp,
    int? targetXp,
    int? totalCoins,
    int? streakDays,
    int? badgesCount,
    int? completedChallengesCount,
    int? rewardsCount,
  }) {
    return UserProgress(
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      targetXp: targetXp ?? this.targetXp,
      totalCoins: totalCoins ?? this.totalCoins,
      streakDays: streakDays ?? this.streakDays,
      badgesCount: badgesCount ?? this.badgesCount,
      completedChallengesCount:
          completedChallengesCount ?? this.completedChallengesCount,
      rewardsCount: rewardsCount ?? this.rewardsCount,
    );
  }
}

/// A walking or fitness challenge.
class ChallengeItem {
  final String id;
  final String title;
  final String description;
  final ChallengeIconType iconType;
  final int target;
  final int progress;
  final String unit;
  final int rewardCoins;
  final int rewardXp;
  final ChallengeType type;
  final bool isCompleted;

  const ChallengeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.iconType,
    required this.target,
    this.progress = 0,
    required this.unit,
    required this.rewardCoins,
    this.rewardXp = 40,
    required this.type,
    this.isCompleted = false,
  });

  double get progressFraction =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  String get formattedProgress {
    if (unit == 'days') {
      return '$progress / $target days';
    }
    return '$progress / ${NumberFormat('#,###').format(target)}';
  }

  ChallengeItem copyWith({
    String? id,
    String? title,
    String? description,
    ChallengeIconType? iconType,
    int? target,
    int? progress,
    String? unit,
    int? rewardCoins,
    int? rewardXp,
    ChallengeType? type,
    bool? isCompleted,
  }) {
    return ChallengeItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconType: iconType ?? this.iconType,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      unit: unit ?? this.unit,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      rewardXp: rewardXp ?? this.rewardXp,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// An achievement badge item.
class AchievementBadge {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isUnlocked = false,
    this.unlockedAt,
  });
}

/// A reward item that can be claimed with coins.
class ChallengeRewardItem {
  final String id;
  final String title;
  final String description;
  final int coinCost;
  final IconData icon;
  final bool isClaimed;
  final DateTime? claimedAt;

  const ChallengeRewardItem({
    required this.id,
    required this.title,
    required this.description,
    required this.coinCost,
    required this.icon,
    this.isClaimed = false,
    this.claimedAt,
  });
}
