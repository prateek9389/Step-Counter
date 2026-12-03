import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../../../models/daily_stat.dart';
import '../../../models/walk_session.dart';
import '../../../providers/step_provider.dart';
import '../domain/models/activity_entry.dart';

/// Helper repository transforming real Firestore stats, live steps, and GPS walk sessions
/// into Day, Week, Month, and Year Activity History summaries and activity cards.
class ActivityRepository {
  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthShort = [
    'J',
    'F',
    'M',
    'A',
    'M',
    'J',
    'J',
    'A',
    'S',
    'O',
    'N',
    'D',
  ];

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Calculates week start (Monday 00:00) for a given anchor date.
  DateTime getWeekStart(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  /// Calculates week end (Sunday 00:00) for a given anchor date.
  DateTime getWeekEnd(DateTime date) {
    return getWeekStart(date).add(const Duration(days: 6));
  }

  /// Number of days in a calendar month.
  int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Map<String, DailyStat> _indexStatsByDay(List<DailyStat> dailyStats) {
    final map = <String, DailyStat>{};
    for (final s in dailyStats) {
      map[_dayKey(s.date)] = s;
    }
    return map;
  }

  Map<String, List<WalkSession>> _indexWalksByDay(List<WalkSession> walks) {
    final map = <String, List<WalkSession>>{};
    for (final w in walks) {
      map.putIfAbsent(_dayKey(w.startTime), () => []).add(w);
    }
    return map;
  }

  /// Resolves real steps, distance, calories, and active minutes for a single calendar day.
  ({int steps, double km, int kcal, int minutes}) _resolveDayMetrics({
    required DateTime day,
    required DateTime today,
    required Map<String, DailyStat> statsByDay,
    required Map<String, List<WalkSession>> walksByDay,
    required StepState stepState,
  }) {
    final key = _dayKey(day);
    final doc = statsByDay[key];
    final currentWeekStart = getWeekStart(today);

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
      if (steps > 0 || doc != null) {
        return (steps: steps, km: km, kcal: kcal, minutes: mins);
      }
    }

    if (doc != null) {
      return (
        steps: doc.steps,
        km: doc.distanceKm,
        kcal: doc.calories,
        minutes: doc.activeMinutes,
      );
    }

    // Fallback to live week array for days earlier in the current Monday-Sunday week
    if (!day.isBefore(currentWeekStart) && !day.isAfter(today)) {
      final idx = day.weekday - 1;
      if (idx >= 0 && idx < stepState.weeklySteps.length) {
        final steps = stepState.weeklySteps[idx];
        if (steps > 0) {
          return (
            steps: steps,
            km: steps * 0.00075,
            kcal: (steps * 0.042).round(),
            minutes: (steps / 100).round(),
          );
        }
      }
    }

    // Fallback to completed walk sessions recorded on this historical day if no DailyStat exists
    final walksOnDay = walksByDay[key];
    if (walksOnDay != null && walksOnDay.isNotEmpty) {
      int wSteps = 0;
      double wKm = 0.0;
      int wKcal = 0;
      int wSeconds = 0;
      for (final w in walksOnDay) {
        wSteps += w.steps;
        wKm += w.distanceKm;
        wKcal += w.calories;
        wSeconds += w.durationSeconds;
      }
      return (
        steps: wSteps,
        km: wKm,
        kcal: wKcal,
        minutes: (wSeconds / 60).round(),
      );
    }

    return (steps: 0, km: 0.0, kcal: 0, minutes: 0);
  }

  /// Builds real day summary + 8 3-hour activity buckets for [anchorDate].
  DayDetailSummary buildDaySummary({
    required DateTime anchorDate,
    required List<DailyStat> dailyStats,
    required List<WalkSession> walks,
    required StepState stepState,
    int dailyGoal = 10000,
  }) {
    final day = DateTime(anchorDate.year, anchorDate.month, anchorDate.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final statsByDay = _indexStatsByDay(dailyStats);
    final walksByDay = _indexWalksByDay(walks);
    final key = _dayKey(day);

    final metrics = _resolveDayMetrics(
      day: day,
      today: today,
      statsByDay: statsByDay,
      walksByDay: walksByDay,
      stepState: stepState,
    );

    final doc = statsByDay[key];
    final hourlyRaw = List<int>.filled(24, 0);

    if (doc != null) {
      doc.hourlySteps.forEach((hourKey, count) {
        final parsedHour = int.tryParse(hourKey.split(':').first);
        if (parsedHour != null && parsedHour >= 0 && parsedHour < 24) {
          hourlyRaw[parsedHour] = math.max(hourlyRaw[parsedHour], count);
        }
      });
    }

    if (_isSameDay(day, today)) {
      stepState.hourlySteps.forEach((hourKey, count) {
        final parsedHour = int.tryParse(hourKey.split(':').first);
        if (parsedHour != null && parsedHour >= 0 && parsedHour < 24) {
          hourlyRaw[parsedHour] = math.max(hourlyRaw[parsedHour], count);
        }
      });
    }

    // Group 24 hours into 8 clean 3-hour blocks and incorporate completed walk sessions
    final bucketSums = List<int>.filled(8, 0);
    for (int h = 0; h < 24; h++) {
      bucketSums[h ~/ 3] += hourlyRaw[h];
    }

    final walksOnDay = walksByDay[key] ?? const [];
    final walkBucketSums = List<int>.filled(8, 0);
    for (final w in walksOnDay) {
      walkBucketSums[w.startTime.hour.clamp(0, 23) ~/ 3] += w.steps;
    }
    for (int i = 0; i < 8; i++) {
      bucketSums[i] = math.max(bucketSums[i], walkBucketSums[i]);
    }

    int maxBucket = 0;
    int maxIdx = -1;
    for (int i = 0; i < 8; i++) {
      if (bucketSums[i] > maxBucket) {
        maxBucket = bucketSums[i];
        maxIdx = i;
      }
    }

    const bucketLabels = ['12a', '3a', '6a', '9a', '12p', '3p', '6p', '9p'];
    const bucketFull = [
      '12 AM–3 AM',
      '3 AM–6 AM',
      '6 AM–9 AM',
      '9 AM–12 PM',
      '12 PM–3 PM',
      '3 PM–6 PM',
      '6 PM–9 PM',
      '9 PM–12 AM',
    ];

    final buckets = List.generate(8, (i) {
      return PeriodBarEntry(
        label: bucketLabels[i],
        fullLabel: bucketFull[i],
        steps: bucketSums[i],
        isHighlighted: i == maxIdx && maxBucket > 0,
      );
    });

    final safeGoal = dailyGoal > 0 ? dailyGoal : 10000;
    return DayDetailSummary(
      date: day,
      totalSteps: metrics.steps,
      targetSteps: safeGoal,
      totalKm: metrics.km,
      totalCalories: metrics.kcal,
      totalDuration: Duration(minutes: metrics.minutes),
      hourlyBuckets: buckets,
    );
  }

  /// Builds real week summary metrics for the week containing [anchorDate].
  WeekSummary buildWeekSummary({
    required DateTime anchorDate,
    required List<DailyStat> dailyStats,
    required StepState stepState,
    List<WalkSession> walks = const [],
    int dailyGoal = 10000,
  }) {
    final start = getWeekStart(anchorDate);
    final end = getWeekEnd(anchorDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final statsByDay = _indexStatsByDay(dailyStats);
    final walksByDay = _indexWalksByDay(walks);

    int totalSteps = 0;
    double totalKm = 0.0;
    int totalCalories = 0;
    int totalMinutes = 0;

    for (int i = 0; i < 7; i++) {
      final day = start.add(Duration(days: i));
      final m = _resolveDayMetrics(
        day: day,
        today: today,
        statsByDay: statsByDay,
        walksByDay: walksByDay,
        stepState: stepState,
      );
      totalSteps += m.steps;
      totalKm += m.km;
      totalCalories += m.kcal;
      totalMinutes += m.minutes;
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
    List<WalkSession> walks = const [],
  }) {
    final start = getWeekStart(anchorDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final statsByDay = _indexStatsByDay(dailyStats);
    final walksByDay = _indexWalksByDay(walks);

    return List.generate(7, (index) {
      final dayDate = start.add(Duration(days: index));
      final isUpcoming = dayDate.isAfter(today);
      final metrics = _resolveDayMetrics(
        day: dayDate,
        today: today,
        statsByDay: statsByDay,
        walksByDay: walksByDay,
        stepState: stepState,
      );

      return DayScheduleEntry(
        date: dayDate,
        weekday: _weekdays[index],
        dayNumber: dayDate.day,
        isCompleted: !isUpcoming && metrics.steps > 0,
        isUpcoming: isUpcoming,
        totalSteps: metrics.steps,
      );
    });
  }

  /// Builds real month summary, KPI stats, and calendar grid for the month of [anchorDate].
  MonthSummary buildMonthSummary({
    required DateTime anchorDate,
    required List<DailyStat> dailyStats,
    required List<WalkSession> walks,
    required StepState stepState,
    int dailyGoal = 10000,
  }) {
    final year = anchorDate.year;
    final month = anchorDate.month;
    final totalDays = daysInMonth(year, month);
    final monthStart = DateTime(year, month, 1);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final statsByDay = _indexStatsByDay(dailyStats);
    final walksByDay = _indexWalksByDay(walks);
    final safeGoal = dailyGoal > 0 ? dailyGoal : 10000;

    int totalSteps = 0;
    double totalKm = 0.0;
    int totalCalories = 0;
    int totalMinutes = 0;
    int activeDays = 0;
    DateTime? bestDayDate;
    int bestDaySteps = 0;
    final cells = <MonthDayCell>[];

    for (int d = 1; d <= totalDays; d++) {
      final dayDate = DateTime(year, month, d);
      final isFuture = dayDate.isAfter(today);
      final m = _resolveDayMetrics(
        day: dayDate,
        today: today,
        statsByDay: statsByDay,
        walksByDay: walksByDay,
        stepState: stepState,
      );
      totalSteps += m.steps;
      totalKm += m.km;
      totalCalories += m.kcal;
      totalMinutes += m.minutes;

      if (m.steps > 0) {
        activeDays++;
        if (m.steps > bestDaySteps) {
          bestDaySteps = m.steps;
          bestDayDate = dayDate;
        }
      }

      cells.add(
        MonthDayCell(
          date: dayDate,
          dayNumber: d,
          steps: m.steps,
          hasActivity: m.steps > 0,
          goalReached: m.steps >= safeGoal,
          isFuture: isFuture,
        ),
      );
    }

    return MonthSummary(
      monthStart: monthStart,
      totalSteps: totalSteps,
      targetSteps: safeGoal * totalDays,
      totalKm: totalKm,
      totalCalories: totalCalories,
      totalDuration: Duration(minutes: totalMinutes),
      activeDays: activeDays,
      daysInMonth: totalDays,
      averageDailySteps: activeDays > 0 ? (totalSteps / activeDays).round() : 0,
      bestDayDate: bestDayDate,
      bestDaySteps: bestDaySteps,
      calendarDays: cells,
    );
  }

  /// Builds real year summary + 12 monthly totals for [anchorDate.year].
  YearSummary buildYearSummary({
    required DateTime anchorDate,
    required List<DailyStat> dailyStats,
    required List<WalkSession> walks,
    required StepState stepState,
    int dailyGoal = 10000,
    int? selectedMonth,
  }) {
    final year = anchorDate.year;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final statsByDay = _indexStatsByDay(dailyStats);
    final walksByDay = _indexWalksByDay(walks);
    final safeGoal = dailyGoal > 0 ? dailyGoal : 10000;

    int totalSteps = 0;
    double totalKm = 0.0;
    int totalCalories = 0;
    int totalMinutes = 0;
    int activeDays = 0;
    int activeMonths = 0;
    int bestMonthNumber = 0;
    int bestMonthSteps = 0;

    final monthlyTotals = List<int>.filled(12, 0);

    for (int mIdx = 1; mIdx <= 12; mIdx++) {
      final count = daysInMonth(year, mIdx);
      int mSteps = 0;
      for (int d = 1; d <= count; d++) {
        final dayDate = DateTime(year, mIdx, d);
        final metrics = _resolveDayMetrics(
          day: dayDate,
          today: today,
          statsByDay: statsByDay,
          walksByDay: walksByDay,
          stepState: stepState,
        );
        mSteps += metrics.steps;
        totalKm += metrics.km;
        totalCalories += metrics.kcal;
        totalMinutes += metrics.minutes;
        if (metrics.steps > 0) {
          activeDays++;
        }
      }
      monthlyTotals[mIdx - 1] = mSteps;
      totalSteps += mSteps;
      if (mSteps > 0) {
        activeMonths++;
        if (mSteps > bestMonthSteps) {
          bestMonthSteps = mSteps;
          bestMonthNumber = mIdx;
        }
      }
    }

    final highlightMonth = selectedMonth ??
        (bestMonthSteps > 0
            ? bestMonthNumber
            : (year == now.year ? now.month : 0));

    final monthEntries = List.generate(12, (idx) {
      final monthNum = idx + 1;
      return MonthBarEntry(
        monthNumber: monthNum,
        shortLabel: _monthShort[idx],
        fullLabel: _monthNames[idx],
        steps: monthlyTotals[idx],
        isHighlighted: monthNum == highlightMonth,
      );
    });

    final daysInYear =
        DateTime(year + 1, 1, 1).difference(DateTime(year, 1, 1)).inDays;

    return YearSummary(
      year: year,
      totalSteps: totalSteps,
      targetSteps: safeGoal * daysInYear,
      totalKm: totalKm,
      totalCalories: totalCalories,
      totalDuration: Duration(minutes: totalMinutes),
      activeDays: activeDays,
      activeMonths: activeMonths,
      bestMonthNumber: bestMonthNumber,
      bestMonthSteps: bestMonthSteps,
      months: monthEntries,
    );
  }

  /// Converts real completed [WalkSession] records into filtered & sorted UI [ActivityEntry] cards.
  List<ActivityEntry> mapAndFilterWalks({
    required List<WalkSession> walks,
    DateTime? filterDate,
    DateTime? rangeStart,
    DateTime? rangeEnd,
    String searchQuery = '',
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
      filtered = filtered.where((e) => _isSameDay(e.date, filterDate)).toList();
    } else if (rangeStart != null && rangeEnd != null) {
      final startDay =
          DateTime(rangeStart.year, rangeStart.month, rangeStart.day);
      final endDay = DateTime(rangeEnd.year, rangeEnd.month, rangeEnd.day);
      filtered = filtered.where((e) {
        final d = DateTime(e.date.year, e.date.month, e.date.day);
        return !d.isBefore(startDay) && !d.isAfter(endDay);
      }).toList();
    }

    final trimmedQuery = searchQuery.trim().toLowerCase();
    if (trimmedQuery.isNotEmpty) {
      filtered = filtered.where((e) {
        return e.title.toLowerCase().contains(trimmedQuery) ||
            e.type.toLowerCase().contains(trimmedQuery) ||
            e.monthAbbr.toLowerCase().contains(trimmedQuery) ||
            e.weekdayAbbr.toLowerCase().contains(trimmedQuery) ||
            e.time.toLowerCase().contains(trimmedQuery) ||
            e.formattedSteps.toLowerCase().contains(trimmedQuery);
      }).toList();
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
