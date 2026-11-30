import '../domain/models/activity_entry.dart';

/// Repository that yields week summaries, day chip states, and activity lists.
class ActivityRepository {
  /// Baseline sample reference date (Thu 26 Nov 2026)
  static final DateTime defaultWeekDate = DateTime(2026, 11, 26);

  List<ActivityEntry> getSampleActivities() {
    return [
      ActivityEntry(
        id: 'walk_01',
        date: DateTime(2026, 11, 26, 13, 28),
        title: 'Afternoon Walk',
        type: 'Walking',
        time: '1:28 PM',
        steps: 8246,
        km: 6.2,
        kcal: 412,
        duration: const Duration(hours: 1, minutes: 12),
        timeOfDay: TimeOfDayCategory.afternoon,
        artVariant: LandscapeArtVariant.hills,
      ),
      ActivityEntry(
        id: 'walk_02',
        date: DateTime(2026, 11, 25, 7, 16),
        title: 'Morning Walk',
        type: 'Walking',
        time: '7:16 AM',
        steps: 9540,
        km: 7.1,
        kcal: 486,
        duration: const Duration(hours: 1, minutes: 28),
        timeOfDay: TimeOfDayCategory.morning,
        artVariant: LandscapeArtVariant.pineForest,
      ),
      ActivityEntry(
        id: 'walk_03',
        date: DateTime(2026, 11, 24, 18, 40),
        title: 'Evening Walk',
        type: 'Walking',
        time: '6:40 PM',
        steps: 6732,
        km: 5.0,
        kcal: 356,
        duration: const Duration(minutes: 58),
        timeOfDay: TimeOfDayCategory.evening,
        artVariant: LandscapeArtVariant.mountains,
      ),
    ];
  }

  /// Calculates week start (Monday) and week end (Sunday) for a given anchor date.
  DateTime getWeekStart(DateTime date) {
    // DateTime.weekday: Monday is 1, Sunday is 7
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: date.weekday - 1));
  }

  DateTime getWeekEnd(DateTime date) {
    final start = getWeekStart(date);
    return start.add(const Duration(days: 6));
  }

  /// Returns the week summary metrics.
  WeekSummary getWeekSummary(DateTime anchorDate) {
    final start = getWeekStart(anchorDate);
    final end = getWeekEnd(anchorDate);

    // Compute dynamically from full week's mock entries plus prior completed days
    const totalSteps = 36420;
    const targetSteps = 50000;
    const totalKm = 28.4;
    const totalCalories = 1860;
    const totalDuration = Duration(hours: 5, minutes: 42);

    return WeekSummary(
      weekStart: start,
      weekEnd: end,
      totalSteps: totalSteps,
      targetSteps: targetSteps,
      totalKm: totalKm,
      totalCalories: totalCalories,
      totalDuration: totalDuration,
    );
  }

  /// Returns 7 day chips (Monday through Sunday) for the current week.
  List<DayScheduleEntry> getDaysForWeek(DateTime anchorDate, {DateTime? selectedDate}) {
    final start = getWeekStart(anchorDate);
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    // Reference today is Thu 26 Nov 2026
    final today = DateTime(2026, 11, 26);

    return List.generate(7, (index) {
      final dayDate = start.add(Duration(days: index));
      final isUpcoming = dayDate.isAfter(today);
      final isCompleted = !isUpcoming;

      return DayScheduleEntry(
        date: dayDate,
        weekday: weekdays[index],
        dayNumber: dayDate.day,
        isCompleted: isCompleted,
        isUpcoming: isUpcoming,
        totalSteps: index == 3 ? 8246 : (index == 2 ? 9540 : (index == 1 ? 6732 : (index == 0 ? 11902 : 0))),
      );
    });
  }

  /// Returns activities filtered and sorted.
  List<ActivityEntry> getFilteredActivities({
    DateTime? filterDate,
    String sortOrder = 'Newest First',
  }) {
    var list = List<ActivityEntry>.from(getSampleActivities());

    if (filterDate != null) {
      list = list.where((e) =>
          e.date.year == filterDate.year &&
          e.date.month == filterDate.month &&
          e.date.day == filterDate.day).toList();
    }

    switch (sortOrder) {
      case 'Oldest First':
        list.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'Most Steps':
        list.sort((a, b) => b.steps.compareTo(a.steps));
        break;
      case 'Newest First':
      default:
        list.sort((a, b) => b.date.compareTo(a.date));
        break;
    }

    return list;
  }
}
