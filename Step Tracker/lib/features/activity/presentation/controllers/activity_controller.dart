import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/daily_stat.dart';
import '../../../../models/walk_session.dart';
import '../../../../providers/stats_provider.dart';
import '../../../../providers/step_provider.dart';
import '../../../../providers/walk_provider.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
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
  final Ref _ref;

  ActivityNotifier(this._repository, this._ref)
      : super(
          _buildInitialState(_repository),
        ) {
    _bindRealStreams();
  }

  static ActivityState _buildInitialState(ActivityRepository repository) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final emptySteps = StepState(
      todaySteps: 0,
      todayDistanceKm: 0.0,
      todayCalories: 0,
      activeMinutes: 0,
      currentStreak: 0,
      currentPaceMinKm: 0.0,
      currentSpeedKmH: 0.0,
      weeklySteps: List.filled(7, 0),
    );
    return ActivityState(
      selectedPeriod: 'Week',
      anchorDate: today,
      selectedDay: null,
      sortOrder: 'Newest First',
      weekSummary: repository.buildWeekSummary(
        anchorDate: today,
        dailyStats: const [],
        stepState: emptySteps,
      ),
      days: repository.buildDaysForWeek(
        anchorDate: today,
        dailyStats: const [],
        stepState: emptySteps,
      ),
      activities: const [],
    );
  }

  void _bindRealStreams() {
    _ref.listen<StepState>(
      stepProvider,
      (_, _) => _recompute(),
      fireImmediately: true,
    );
    _ref.listen<AsyncValue<List<DailyStat>>>(
      allDailyStatsStreamProvider,
      (_, _) => _recompute(),
      fireImmediately: true,
    );
    _ref.listen<AsyncValue<List<WalkSession>>>(
      walkHistoryStreamProvider,
      (_, _) => _recompute(),
      fireImmediately: true,
    );
    _ref.listen<int>(
      dailyStepGoalProvider,
      (_, _) => _recompute(),
      fireImmediately: true,
    );
  }

  void _recompute({
    DateTime? anchorDate,
    DateTime? selectedDay,
    bool clearSelectedDay = false,
    String? sortOrder,
  }) {
    final nextAnchor = anchorDate ?? state.anchorDate;
    final nextSelected =
        clearSelectedDay ? null : (selectedDay ?? state.selectedDay);
    final nextSort = sortOrder ?? state.sortOrder;

    final stepState = _ref.read(stepProvider);
    final dailyStats = _ref.read(allDailyStatsStreamProvider).value ?? const [];
    final walks = _ref.read(walkHistoryStreamProvider).value ?? const [];
    final goal = _ref.read(dailyStepGoalProvider);

    final summary = _repository.buildWeekSummary(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      stepState: stepState,
      dailyGoal: goal,
    );
    final days = _repository.buildDaysForWeek(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      stepState: stepState,
    );
    final activities = _repository.mapAndFilterWalks(
      walks: walks,
      filterDate: nextSelected,
      sortOrder: nextSort,
    );

    state = state.copyWith(
      anchorDate: nextAnchor,
      selectedDay: nextSelected,
      clearSelectedDay: clearSelectedDay,
      sortOrder: nextSort,
      weekSummary: summary,
      days: days,
      activities: activities,
    );
  }

  void selectPeriod(String period) {
    state = state.copyWith(selectedPeriod: period);
  }

  void selectDay(DateTime day) {
    final current = state.selectedDay;
    if (current != null &&
        current.year == day.year &&
        current.month == day.month &&
        current.day == day.day) {
      _recompute(clearSelectedDay: true);
    } else {
      _recompute(selectedDay: day);
    }
  }

  void previousWeek() {
    final newAnchor = state.anchorDate.subtract(const Duration(days: 7));
    _recompute(anchorDate: newAnchor, clearSelectedDay: true);
  }

  void nextWeek() {
    final newAnchor = state.anchorDate.add(const Duration(days: 7));
    _recompute(anchorDate: newAnchor, clearSelectedDay: true);
  }

  void setSortOrder(String sort) {
    _recompute(sortOrder: sort);
  }
}

final activityControllerProvider =
    StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  final repo = ref.watch(activityRepositoryProvider);
  return ActivityNotifier(repo, ref);
});
