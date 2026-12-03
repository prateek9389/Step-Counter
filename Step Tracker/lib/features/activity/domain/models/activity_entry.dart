import 'package:intl/intl.dart';

enum TimeOfDayCategory { morning, afternoon, evening }

enum LandscapeArtVariant { hills, pineForest, mountains }

/// Represents an individual logged walk or workout activity entry.
class ActivityEntry {
  final String id;
  final DateTime date;
  final String title;
  final String type;
  final String time;
  final int steps;
  final double km;
  final int kcal;
  final Duration duration;
  final TimeOfDayCategory timeOfDay;
  final LandscapeArtVariant artVariant;

  const ActivityEntry({
    required this.id,
    required this.date,
    required this.title,
    this.type = 'Walking',
    required this.time,
    required this.steps,
    required this.km,
    required this.kcal,
    required this.duration,
    required this.timeOfDay,
    this.artVariant = LandscapeArtVariant.hills,
  });

  /// Step goal progress fraction (default 10,000 steps per activity)
  double get progress => (steps / 10000.0).clamp(0.0, 1.0);

  /// Formatted duration string for display (e.g. "1 h 12 min" or "58 min")
  String get durationValue {
    final h = duration.inHours;
    final m = duration.inMinutes % 60;
    if (h > 0) {
      return '$h h ${m.toString().padLeft(2, '0')}';
    }
    return '$m';
  }

  String get durationUnit {
    return 'min';
  }

  String get durationFullText {
    final h = duration.inHours;
    final m = duration.inMinutes % 60;
    if (h > 0) {
      return '$h h $m min';
    }
    return '$m min';
  }

  String get formattedSteps => NumberFormat('#,###').format(steps);
  String get formattedKm => km.toStringAsFixed(1);
  String get formattedKcal => NumberFormat('#,###').format(kcal);
  String get weekdayAbbr => DateFormat('EEE').format(date);
  String get dayNumber => DateFormat('d').format(date);
  String get monthAbbr => DateFormat('MMM').format(date);
}

/// Represents one day chip in the seven-day week strip (Mon - Sun).
class DayScheduleEntry {
  final DateTime date;
  final String weekday;
  final int dayNumber;
  final bool isCompleted;
  final bool isUpcoming;
  final int totalSteps;

  const DayScheduleEntry({
    required this.date,
    required this.weekday,
    required this.dayNumber,
    required this.isCompleted,
    required this.isUpcoming,
    this.totalSteps = 0,
  });
}

/// Computed weekly summary metrics.
class WeekSummary {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int totalSteps;
  final int targetSteps;
  final double totalKm;
  final int totalCalories;
  final Duration totalDuration;

  const WeekSummary({
    required this.weekStart,
    required this.weekEnd,
    required this.totalSteps,
    this.targetSteps = 50000,
    required this.totalKm,
    required this.totalCalories,
    required this.totalDuration,
  });

  double get progressFraction => (totalSteps / targetSteps).clamp(0.0, 1.0);
  int get progressPercent => (progressFraction * 100).toInt();

  String get formattedSteps => NumberFormat('#,###').format(totalSteps);
  String get formattedTargetSteps => NumberFormat('#,###').format(targetSteps);
  String get formattedKm => totalKm.toStringAsFixed(1);
  String get formattedCalories => NumberFormat('#,###').format(totalCalories);

  String get formattedDuration {
    final h = totalDuration.inHours;
    final m = totalDuration.inMinutes % 60;
    return '$h h $m min';
  }

  String get formattedDateRange {
    final startDay = DateFormat('d').format(weekStart);
    final endDay = DateFormat('d').format(weekEnd);
    final monthYear = DateFormat('MMM yyyy').format(weekEnd);
    return '$startDay – $endDay $monthYear';
  }

  String get formattedFullRange {
    final startFormat = DateFormat('MMM d').format(weekStart);
    final endFormat = DateFormat('MMM d, yyyy').format(weekEnd);
    return '$startFormat – $endFormat';
  }
}

/// Reusable bar entry used by Day hourly breakdown and Year monthly breakdown charts.
class PeriodBarEntry {
  final String label;
  final String fullLabel;
  final int steps;
  final bool isHighlighted;

  const PeriodBarEntry({
    required this.label,
    required this.fullLabel,
    required this.steps,
    this.isHighlighted = false,
  });
}

/// Computed real metrics for a single calendar day.
class DayDetailSummary {
  final DateTime date;
  final int totalSteps;
  final int targetSteps;
  final double totalKm;
  final int totalCalories;
  final Duration totalDuration;
  final List<PeriodBarEntry> hourlyBuckets;

  const DayDetailSummary({
    required this.date,
    required this.totalSteps,
    this.targetSteps = 10000,
    required this.totalKm,
    required this.totalCalories,
    required this.totalDuration,
    required this.hourlyBuckets,
  });

  WeekSummary get asSummary => WeekSummary(
        weekStart: date,
        weekEnd: date,
        totalSteps: totalSteps,
        targetSteps: targetSteps,
        totalKm: totalKm,
        totalCalories: totalCalories,
        totalDuration: totalDuration,
      );

  String get formattedTitle {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized == today) return 'Today';
    if (normalized == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }
    return DateFormat('EEE, MMM d').format(date);
  }

  String get formattedFullDate => DateFormat('EEEE, MMM d, yyyy').format(date);
  String get formattedNavDate => DateFormat('EEE, MMM d, yyyy').format(date);
}

/// Single day cell inside the Month view calendar grid.
class MonthDayCell {
  final DateTime date;
  final int dayNumber;
  final int steps;
  final bool hasActivity;
  final bool goalReached;
  final bool isFuture;

  const MonthDayCell({
    required this.date,
    required this.dayNumber,
    required this.steps,
    required this.hasActivity,
    required this.goalReached,
    required this.isFuture,
  });
}

/// Computed real metrics for a full calendar month.
class MonthSummary {
  final DateTime monthStart;
  final int totalSteps;
  final int targetSteps;
  final double totalKm;
  final int totalCalories;
  final Duration totalDuration;
  final int activeDays;
  final int daysInMonth;
  final int averageDailySteps;
  final DateTime? bestDayDate;
  final int bestDaySteps;
  final List<MonthDayCell> calendarDays;

  const MonthSummary({
    required this.monthStart,
    required this.totalSteps,
    required this.targetSteps,
    required this.totalKm,
    required this.totalCalories,
    required this.totalDuration,
    required this.activeDays,
    required this.daysInMonth,
    required this.averageDailySteps,
    required this.bestDayDate,
    required this.bestDaySteps,
    required this.calendarDays,
  });

  WeekSummary get asSummary => WeekSummary(
        weekStart: monthStart,
        weekEnd: DateTime(monthStart.year, monthStart.month, daysInMonth),
        totalSteps: totalSteps,
        targetSteps: targetSteps,
        totalKm: totalKm,
        totalCalories: totalCalories,
        totalDuration: totalDuration,
      );

  String get formattedTitle {
    final now = DateTime.now();
    if (monthStart.year == now.year && monthStart.month == now.month) {
      return 'This Month';
    }
    return DateFormat('MMMM').format(monthStart);
  }

  String get formattedRange =>
      '1 – $daysInMonth ${DateFormat('MMM yyyy').format(monthStart)}';

  String get formattedMonthYear => DateFormat('MMMM yyyy').format(monthStart);
}

/// Single month bar entry in the Year view 12-month chart.
class MonthBarEntry {
  final int monthNumber;
  final String shortLabel;
  final String fullLabel;
  final int steps;
  final bool isHighlighted;

  const MonthBarEntry({
    required this.monthNumber,
    required this.shortLabel,
    required this.fullLabel,
    required this.steps,
    this.isHighlighted = false,
  });
}

/// Computed real metrics for a full calendar year.
class YearSummary {
  final int year;
  final int totalSteps;
  final int targetSteps;
  final double totalKm;
  final int totalCalories;
  final Duration totalDuration;
  final int activeDays;
  final int activeMonths;
  final int bestMonthNumber;
  final int bestMonthSteps;
  final List<MonthBarEntry> months;

  const YearSummary({
    required this.year,
    required this.totalSteps,
    required this.targetSteps,
    required this.totalKm,
    required this.totalCalories,
    required this.totalDuration,
    required this.activeDays,
    required this.activeMonths,
    required this.bestMonthNumber,
    required this.bestMonthSteps,
    required this.months,
  });

  WeekSummary get asSummary => WeekSummary(
        weekStart: DateTime(year, 1, 1),
        weekEnd: DateTime(year, 12, 31),
        totalSteps: totalSteps,
        targetSteps: targetSteps,
        totalKm: totalKm,
        totalCalories: totalCalories,
        totalDuration: totalDuration,
      );

  String get formattedTitle =>
      year == DateTime.now().year ? 'This Year' : '$year';

  String get formattedRange => 'Jan – Dec $year';

  String get bestMonthName {
    if (bestMonthNumber < 1 || bestMonthNumber > 12 || bestMonthSteps <= 0) {
      return '—';
    }
    return DateFormat('MMM').format(DateTime(year, bestMonthNumber, 1));
  }
}
