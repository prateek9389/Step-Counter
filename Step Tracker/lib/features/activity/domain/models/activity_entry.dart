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
