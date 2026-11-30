import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/activity_repository.dart';
import '../../domain/models/activity_entry.dart';

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository();
});

class ActivityState {
  final String selectedPeriod;
  final DateTime anchorDate;
  final DateTime? selectedDay;
  final String sortOrder;
  final WeekSummary weekSummary;
  final List<DayScheduleEntry> days;
  final List<ActivityEntry> activities;

  const ActivityState({
    required this.selectedPeriod,
    required this.anchorDate,
    required this.selectedDay,
    required this.sortOrder,
    required this.weekSummary,
    required this.days,
    required this.activities,
  });

  ActivityState copyWith({
    String? selectedPeriod,
    DateTime? anchorDate,
    DateTime? selectedDay,
    bool clearSelectedDay = false,
    String? sortOrder,
    WeekSummary? weekSummary,
    List<DayScheduleEntry>? days,
    List<ActivityEntry>? activities,
  }) {
    return ActivityState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      anchorDate: anchorDate ?? this.anchorDate,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
      sortOrder: sortOrder ?? this.sortOrder,
      weekSummary: weekSummary ?? this.weekSummary,
      days: days ?? this.days,
      activities: activities ?? this.activities,
    );
  }
}

class ActivityNotifier extends StateNotifier<ActivityState> {
  final ActivityRepository _repository;

  ActivityNotifier(this._repository)
      : super(
          ActivityState(
            selectedPeriod: 'Week',
            anchorDate: DateTime(2026, 11, 26),
            selectedDay: DateTime(2026, 11, 26),
            sortOrder: 'Newest First',
            weekSummary: _repository.getWeekSummary(DateTime(2026, 11, 26)),
            days: _repository.getDaysForWeek(DateTime(2026, 11, 26)),
            activities: _repository.getFilteredActivities(
              filterDate: null, // show all week activities or selected day
              sortOrder: 'Newest First',
            ),
          ),
        );

  void selectPeriod(String period) {
    state = state.copyWith(selectedPeriod: period);
  }

  void selectDay(DateTime day) {
    if (state.selectedDay != null &&
        state.selectedDay!.year == day.year &&
        state.selectedDay!.month == day.month &&
        state.selectedDay!.day == day.day) {
      // Keep selected or toggle
      state = state.copyWith(clearSelectedDay: true);
    } else {
      state = state.copyWith(selectedDay: day);
    }
  }

  void previousWeek() {
    final newAnchor = state.anchorDate.subtract(const Duration(days: 7));
    _updateWeek(newAnchor);
  }

  void nextWeek() {
    final newAnchor = state.anchorDate.add(const Duration(days: 7));
    _updateWeek(newAnchor);
  }

  void setSortOrder(String sort) {
    state = state.copyWith(
      sortOrder: sort,
      activities: _repository.getFilteredActivities(
        filterDate: state.selectedDay,
        sortOrder: sort,
      ),
    );
  }

  void _updateWeek(DateTime newAnchor) {
    final summary = _repository.getWeekSummary(newAnchor);
    final days = _repository.getDaysForWeek(newAnchor);
    final activities = _repository.getFilteredActivities(
      filterDate: state.selectedDay,
      sortOrder: state.sortOrder,
    );
    state = state.copyWith(
      anchorDate: newAnchor,
      weekSummary: summary,
      days: days,
      activities: activities,
    );
  }
}

final activityControllerProvider =
    StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  final repo = ref.watch(activityRepositoryProvider);
  return ActivityNotifier(repo);
});
