import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../../../models/daily_stat.dart';
import '../../../models/walk_session.dart';
import '../../../providers/step_provider.dart';
import '../domain/models/activity_entry.dart';

/// Helper repository transforming real Firestore stats, live steps, and GPS walk sessions
/// into Activity History summaries, day strips, and activity cards.
class ActivityRepository {
  /// Calculates week start (Monday 00:00) for a given anchor date.
  DateTime getWeekStart(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  /// Calculates week end (Sunday 00:00) for a given anchor date.
  DateTime getWeekEnd(DateTime date) {
    return getWeekStart(date).add(const Duration(days: 6));
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Builds real week summary metrics for the week containing [anchorDate].
  WeekSummary buildWeekSummary({
    required DateTime anchorDate,
    required List<DailyStat> dailyStats,
    required StepState stepState,
    int dailyGoal = 10000,
  }) {
    final start = getWeekStart(anchorDate);
    final end = getWeekEnd(anchorDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final statsByDay = <String, DailyStat>{};
    for (final s in dailyStats) {
      statsByDay['${s.date.year}-${s.date.month}-${s.date.day}'] = s;
    }

    int totalSteps = 0;
    double totalKm = 0.0;
    int totalCalories = 0;
    int totalMinutes = 0;

    for (int i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      final key = '${day.year}-${day.month}-${day.day}';
      final doc = statsByDay[key];

      if (_isSameDay(day, today)) {
        final steps = math.max(stepState.todaySteps, doc?.steps ?? 0);
        final km = stepState.todayDistanceKm > 0
            ? stepState.todayDistanceKm
            : (doc?.distanceKm ?? 0.0);
        final kcal = stepState.todayCalories > 0
            ? stepState.todayCalories
            : (doc?.calories ?? 0);
        final mins = stepState.activeMinutes > 0
            ? stepState.activeMinutes
            : (doc?.activeMinutes ?? 0);
        totalSteps += steps;
        totalKm += km;
        totalCalories += kcal;
        totalMinutes += mins;
      } else if (doc != null) {
        totalSteps += doc.steps;
        totalKm += doc.distanceKm;
        totalCalories += doc.calories;
        totalMinutes += doc.activeMinutes;
      } else if (day.isAfter(today.subtract(Duration(days: today.weekday))) &&
          !day.isAfter(today) &&
          i < stepState.weeklySteps.length) {
        final steps = stepState.weeklySteps[i];
        totalSteps += steps;
        totalKm += steps * 0.00075;
        totalCalories += (steps * 0.042).round();
        totalMinutes += (steps / 100).round();
      }
    }

    final safeDailyGoal = dailyGoal > 0 ? dailyGoal : 10000;
    return WeekSummary(
      weekStart: start,
      weekEnd: end,
      totalSteps: totalSteps,
      targetSteps: safeDailyGoal * 7,
      totalKm: totalKm,
      totalCalories: totalCalories,
      totalDuration: Duration(minutes: totalMinutes),
    );
  }

  /// Builds 7 real day chips (Monday through Sunday) for the week containing [anchorDate].
  List<DayScheduleEntry> buildDaysForWeek({
    required DateTime anchorDate,
    required List<DailyStat> dailyStats,
    required StepState stepState,
  }) {
    final start = getWeekStart(anchorDate);
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final statsByDay = <String, int>{};
    for (final s in dailyStats) {
      statsByDay['${s.date.year}-${s.date.month}-${s.date.day}'] = s.steps;
    }

    return List.generate(7, (index) {
      final dayDate = start.add(Duration(days: index));
      final isUpcoming = dayDate.isAfter(today);
      final key = '${dayDate.year}-${dayDate.month}-${dayDate.day}';
      int steps = statsByDay[key] ?? 0;

      if (_isSameDay(dayDate, today)) {
        steps = math.max(steps, stepState.todaySteps);
      } else if (dayDate.isAfter(today.subtract(Duration(days: today.weekday))) &&
          !dayDate.isAfter(today) &&
          index < stepState.weeklySteps.length) {
        steps = math.max(steps, stepState.weeklySteps[index]);
      }

      return DayScheduleEntry(
        date: dayDate,
        weekday: weekdays[index],
        dayNumber: dayDate.day,
        isCompleted: !isUpcoming && steps > 0,
        isUpcoming: isUpcoming,
        totalSteps: steps,
      );
    });
  }

  /// Converts real completed [WalkSession] records into UI [ActivityEntry] cards.
  List<ActivityEntry> mapAndFilterWalks({
    required List<WalkSession> walks,
    DateTime? filterDate,
    String sortOrder = 'Newest First',
  }) {
    final entries = walks.map((session) {
      final start = session.startTime;
      final hour = start.hour;
      final TimeOfDayCategory category;
      final String title;
      final LandscapeArtVariant art;

      if (hour < 12) {
        category = TimeOfDayCategory.morning;
        title = 'Morning Walk';
        art = LandscapeArtVariant.pineForest;
      } else if (hour < 17) {
        category = TimeOfDayCategory.afternoon;
        title = 'Afternoon Walk';
        art = LandscapeArtVariant.hills;
      } else {
        category = TimeOfDayCategory.evening;
        title = 'Evening Walk';
        art = LandscapeArtVariant.mountains;
      }

      return ActivityEntry(
        id: session.id,
        date: start,
        title: title,
        type: 'Walking',
        time: DateFormat('h:mm a').format(start),
        steps: session.steps,
        km: session.distanceKm,
        kcal: session.calories,
        duration: Duration(seconds: session.durationSeconds),
        timeOfDay: category,
        artVariant: art,
      );
    }).toList();

    var filtered = entries;
    if (filterDate != null) {
      filtered = entries
          .where((e) => _isSameDay(e.date, filterDate))
          .toList();
    }

    switch (sortOrder) {
      case 'Oldest First':
        filtered.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'Most Steps':
        filtered.sort((a, b) => b.steps.compareTo(a.steps));
        break;
      case 'Newest First':
      default:
        filtered.sort((a, b) => b.date.compareTo(a.date));
        break;
    }

    return filtered;
  }
}
