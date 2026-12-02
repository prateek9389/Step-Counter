import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/challenge_provider.dart';
import '../../../../providers/profile_provider.dart';
import '../../../../providers/stats_provider.dart';
import '../../../../providers/step_provider.dart';
import '../../../challenges/presentation/controllers/challenges_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/models/home_models.dart';

/// Live daily stats derived strictly from device pedometer + Firestore daily_stats.
final dailyStatsProvider = Provider<DailyStats>((ref) {
  final profile = ref.watch(profileControllerProvider);
  final goal = profile.dailyGoal > 0 ? profile.dailyGoal : 10000;
  final stepState = ref.watch(stepProvider);
  final todayStat = ref.watch(todayStatStreamProvider).value;

  final steps = stepState.todaySteps > 0
      ? stepState.todaySteps
      : (todayStat?.steps ?? 0);
  final distanceKm = stepState.todayDistanceKm > 0
      ? stepState.todayDistanceKm
      : (todayStat?.distanceKm ?? 0.0);
  final calories = stepState.todayCalories > 0
      ? stepState.todayCalories
      : (todayStat?.calories ?? 0);
  final activeMinutes = stepState.activeMinutes > 0
      ? stepState.activeMinutes
      : (todayStat?.activeMinutes ?? 0);

  return DailyStats(
    steps: steps,
    goal: goal,
    calories: calories,
    distanceKm: distanceKm,
    activeMinutes: activeMinutes,
  );
});

/// Real Mon–Sun weekly steps merged from stepProvider + Firestore allDailyStatsStreamProvider.
final weeklyStatsProvider = Provider<WeeklyStats>((ref) {
  final profile = ref.watch(profileControllerProvider);
  final goal = profile.dailyGoal > 0 ? profile.dailyGoal : 10000;
  final stepState = ref.watch(stepProvider);
  final dailyStats = ref.watch(dailyStatsProvider);
  final allStats = ref.watch(allDailyStatsStreamProvider).value ?? const [];

  final now = DateTime.now();
  final todayDate = DateTime(now.year, now.month, now.day);
  final monday = todayDate.subtract(Duration(days: todayDate.weekday - 1));
  final todayIdx = todayDate.weekday - 1;

  // Map date strings -> recorded steps
  final statsByDate = <String, int>{};
  int bestDaySteps = dailyStats.steps;
  for (final s in allStats) {
    final key = '${s.date.year}-${s.date.month}-${s.date.day}';
    statsByDate[key] = s.steps;
    if (s.steps > bestDaySteps) {
      bestDaySteps = s.steps;
    }
  }

  const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final daySteps = List<int>.filled(7, 0);

  for (int i = 0; i < 7; i++) {
    final d = monday.add(Duration(days: i));
    final key = '${d.year}-${d.month}-${d.day}';
    final fromStream = statsByDate[key] ?? 0;
    final fromStepState =
        i < stepState.weeklySteps.length ? stepState.weeklySteps[i] : 0;
    final val = i == todayIdx
        ? math.max(dailyStats.steps, math.max(fromStream, fromStepState))
        : math.max(fromStream, fromStepState);
    daySteps[i] = val;
    if (val > bestDaySteps) bestDaySteps = val;
  }

  // Highlight highest day this week when steps > 0, otherwise highlight today.
  int highlightIdx = todayIdx;
  int maxWeekSteps = 0;
  for (int i = 0; i < 7; i++) {
    if (daySteps[i] > maxWeekSteps) {
      maxWeekSteps = daySteps[i];
      highlightIdx = i;
    }
  }

  final weekDays = List.generate(7, (i) {
    return DailyStepRecord(
      dayName: dayNames[i],
      steps: daySteps[i],
      isHighlighted: i == highlightIdx,
    );
  });

  return WeeklyStats(
    weekDays: weekDays,
    goal: goal,
    bestDaySteps: bestDaySteps,
  );
});

/// Real next challenge progress derived from active Firestore/local challenge & live steps.
final nextChallengeProvider = Provider<NextChallengeInfo>((ref) {
  final daily = ref.watch(dailyStatsProvider);
  final activeChallenges = ref.watch(activeChallengesStreamProvider);

  if (activeChallenges.isNotEmpty) {
    final upcoming = activeChallenges.firstWhere(
      (c) => !c.isCompleted,
      orElse: () => activeChallenges.first,
    );
    final target = upcoming.target > 0 ? upcoming.target.toInt() : 5000;
    final current = upcoming.progress > 0 ? upcoming.progress.toInt() : daily.steps;
    return NextChallengeInfo(
      title: upcoming.title,
      targetSteps: target,
      currentSteps: current,
    );
  }

  final challengesState = ref.watch(challengesControllerProvider);
  final dc = challengesState.dailyChallenge;
  return NextChallengeInfo(
    title: dc.description,
    targetSteps: dc.target,
    currentSteps: daily.steps > dc.progress ? daily.steps : dc.progress,
  );
});

/// Real streak count derived strictly from device/Firestore user stats (0 if no streak yet).
final homeStreakProvider = Provider<StreakInfo>((ref) {
  final stepState = ref.watch(stepProvider);
  final remoteProfile = ref.watch(profileStreamProvider).value;
  final challengesState = ref.watch(challengesControllerProvider);

  final days = math.max(
    stepState.currentStreak,
    math.max(
      remoteProfile?.currentStreak ?? 0,
      challengesState.userProgress.streakDays,
    ),
  );

  return StreakInfo(
    streakDays: days,
    label: '$days Day Streak',
  );
});
