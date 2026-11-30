import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/home_models.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../challenges/presentation/controllers/challenges_controller.dart';

final dailyStatsProvider = Provider<DailyStats>((ref) {
  final profile = ref.watch(profileControllerProvider);
  final goal = profile.dailyGoal > 0 ? profile.dailyGoal : 10000;
  return DailyStats(
    steps: 6842,
    goal: goal,
    calories: 312,
    distanceKm: 4.8,
    activeMinutes: 52,
  );
});

final weeklyStatsProvider = Provider<WeeklyStats>((ref) {
  final profile = ref.watch(profileControllerProvider);
  final goal = profile.dailyGoal > 0 ? profile.dailyGoal : 10000;
  return WeeklyStats(
    weekDays: WeeklyStats.defaultStats.weekDays,
    goal: goal,
    bestDaySteps: 12346,
  );
});

final nextChallengeProvider = Provider<NextChallengeInfo>((ref) {
  final daily = ref.watch(dailyStatsProvider);
  return NextChallengeInfo(
    title: 'Walk 12,000 steps today',
    targetSteps: 12000,
    currentSteps: daily.steps,
  );
});

final homeStreakProvider = Provider<StreakInfo>((ref) {
  final challengesState = ref.watch(challengesControllerProvider);
  final days = challengesState.userProgress.streakDays > 0
      ? challengesState.userProgress.streakDays
      : 5;
  return StreakInfo(
    streakDays: days,
    label: '$days Day Streak',
  );
});
