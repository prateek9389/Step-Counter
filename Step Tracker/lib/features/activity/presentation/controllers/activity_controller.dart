import 'dart:math' as math;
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
  final int? selectedMonth;
  final String searchQuery;
  final String sortOrder;
  final DayDetailSummary daySummary;
  final WeekSummary weekSummary;
  final MonthSummary monthSummary;
  final YearSummary yearSummary;
  final List<DayScheduleEntry> days;
  final List<ActivityEntry> activities;

  const ActivityState({
    required this.selectedPeriod,
    required this.anchorDate,
    required this.selectedDay,
    this.selectedMonth,
    this.searchQuery = '',
    required this.sortOrder,
    required this.daySummary,
    required this.weekSummary,
    required this.monthSummary,
    required this.yearSummary,
    required this.days,
    required this.activities,
  });

  ActivityState copyWith({
    String? selectedPeriod,
    DateTime? anchorDate,
    DateTime? selectedDay,
    bool clearSelectedDay = false,
    int? selectedMonth,
    bool clearSelectedMonth = false,
    String? searchQuery,
    String? sortOrder,
    DayDetailSummary? daySummary,
    WeekSummary? weekSummary,
    MonthSummary? monthSummary,
    YearSummary? yearSummary,
    List<DayScheduleEntry>? days,
    List<ActivityEntry>? activities,
  }) {
    return ActivityState(
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      anchorDate: anchorDate ?? this.anchorDate,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
      selectedMonth:
          clearSelectedMonth ? null : (selectedMonth ?? this.selectedMonth),
      searchQuery: searchQuery ?? this.searchQuery,
      sortOrder: sortOrder ?? this.sortOrder,
      daySummary: daySummary ?? this.daySummary,
      weekSummary: weekSummary ?? this.weekSummary,
      monthSummary: monthSummary ?? this.monthSummary,
      yearSummary: yearSummary ?? this.yearSummary,
      days: days ?? this.days,
      activities: activities ?? this.activities,
    );
  }
}

class ActivityNotifier extends StateNotifier<ActivityState> {
  final ActivityRepository _repository;
  final Ref _ref;

  ActivityNotifier(this._repository, this._ref)
      : super(_buildInitialState(_repository)) {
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
      selectedMonth: null,
      searchQuery: '',
      sortOrder: 'Newest First',
      daySummary: repository.buildDaySummary(
        anchorDate: today,
        dailyStats: const [],
        walks: const [],
        stepState: emptySteps,
      ),
      weekSummary: repository.buildWeekSummary(
        anchorDate: today,
        dailyStats: const [],
        stepState: emptySteps,
      ),
      monthSummary: repository.buildMonthSummary(
        anchorDate: today,
        dailyStats: const [],
        walks: const [],
        stepState: emptySteps,
      ),
      yearSummary: repository.buildYearSummary(
        anchorDate: today,
        dailyStats: const [],
        walks: const [],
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
    String? selectedPeriod,
    DateTime? anchorDate,
    DateTime? selectedDay,
    bool clearSelectedDay = false,
    int? selectedMonth,
    bool clearSelectedMonth = false,
    String? searchQuery,
    String? sortOrder,
  }) {
    final nextPeriod = selectedPeriod ?? state.selectedPeriod;
    final nextAnchor = anchorDate ?? state.anchorDate;
    final nextSelectedDay =
        clearSelectedDay ? null : (selectedDay ?? state.selectedDay);
    final nextSelectedMonth =
        clearSelectedMonth ? null : (selectedMonth ?? state.selectedMonth);
    final nextQuery = searchQuery ?? state.searchQuery;
    final nextSort = sortOrder ?? state.sortOrder;

    final stepState = _ref.read(stepProvider);
    final dailyStats = _ref.read(allDailyStatsStreamProvider).value ?? const [];
    final walks = _ref.read(walkHistoryStreamProvider).value ?? const [];
    final goal = _ref.read(dailyStepGoalProvider);

    final daySummary = _repository.buildDaySummary(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      walks: walks,
      stepState: stepState,
      dailyGoal: goal,
    );
    final weekSummary = _repository.buildWeekSummary(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      stepState: stepState,
      walks: walks,
      dailyGoal: goal,
    );
    final days = _repository.buildDaysForWeek(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      stepState: stepState,
      walks: walks,
    );
    final monthSummary = _repository.buildMonthSummary(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      walks: walks,
      stepState: stepState,
      dailyGoal: goal,
    );
    final yearSummary = _repository.buildYearSummary(
      anchorDate: nextAnchor,
      dailyStats: dailyStats,
      walks: walks,
      stepState: stepState,
      dailyGoal: goal,
      selectedMonth: nextPeriod == 'Year' ? nextSelectedMonth : null,
    );

    DateTime? filterDate;
    DateTime? rangeStart;
    DateTime? rangeEnd;

    switch (nextPeriod) {
      case 'Day':
        filterDate = nextAnchor;
        break;
      case 'Month':
        if (nextSelectedDay != null) {
          filterDate = nextSelectedDay;
        } else {
          final monthEndDay =
              _repository.daysInMonth(nextAnchor.year, nextAnchor.month);
          rangeStart = DateTime(nextAnchor.year, nextAnchor.month, 1);
          rangeEnd = DateTime(nextAnchor.year, nextAnchor.month, monthEndDay);
        }
        break;
      case 'Year':
        if (nextSelectedMonth != null) {
          final monthEndDay =
              _repository.daysInMonth(nextAnchor.year, nextSelectedMonth);
          rangeStart = DateTime(nextAnchor.year, nextSelectedMonth, 1);
          rangeEnd = DateTime(nextAnchor.year, nextSelectedMonth, monthEndDay);
        } else {
          rangeStart = DateTime(nextAnchor.year, 1, 1);
          rangeEnd = DateTime(nextAnchor.year, 12, 31);
        }
        break;
      case 'Week':
      default:
        if (nextSelectedDay != null) {
          filterDate = nextSelectedDay;
        } else {
          rangeStart = weekSummary.weekStart;
          rangeEnd = weekSummary.weekEnd;
        }
        break;
    }

    final activities = _repository.mapAndFilterWalks(
      walks: walks,
      filterDate: filterDate,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      searchQuery: nextQuery,
      sortOrder: nextSort,
    );

    state = state.copyWith(
      selectedPeriod: nextPeriod,
      anchorDate: nextAnchor,
      selectedDay: nextSelectedDay,
      clearSelectedDay: clearSelectedDay,
      selectedMonth: nextSelectedMonth,
      clearSelectedMonth: clearSelectedMonth,
      searchQuery: nextQuery,
      sortOrder: nextSort,
      daySummary: daySummary,
      weekSummary: weekSummary,
      monthSummary: monthSummary,
      yearSummary: yearSummary,
      days: days,
      activities: activities,
    );
  }

  void selectPeriod(String period) {
    if (period == state.selectedPeriod) return;
    _recompute(
      selectedPeriod: period,
      clearSelectedDay: true,
      clearSelectedMonth: true,
    );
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

  void selectMonth(int month) {
    if (state.selectedMonth == month) {
      _recompute(clearSelectedMonth: true);
    } else {
      _recompute(selectedMonth: month);
    }
  }

  DateTime _shiftMonth(DateTime date, int delta) {
    final first = DateTime(date.year, date.month + delta, 1);
    final maxDay = _repository.daysInMonth(first.year, first.month);
    return DateTime(first.year, first.month, math.min(date.day, maxDay));
  }

  DateTime _shiftYear(DateTime date, int delta) {
    final targetYear = date.year + delta;
    final maxDay = _repository.daysInMonth(targetYear, date.month);
    return DateTime(targetYear, date.month, math.min(date.day, maxDay));
  }

  void previousPeriod() {
    switch (state.selectedPeriod) {
      case 'Day':
        _recompute(
          anchorDate: state.anchorDate.subtract(const Duration(days: 1)),
          clearSelectedDay: true,
        );
        break;
      case 'Month':
        _recompute(
          anchorDate: _shiftMonth(state.anchorDate, -1),
          clearSelectedDay: true,
        );
        break;
      case 'Year':
        _recompute(
          anchorDate: _shiftYear(state.anchorDate, -1),
          clearSelectedDay: true,
          clearSelectedMonth: true,
        );
        break;
      case 'Week':
      default:
        previousWeek();
        break;
    }
  }

  void nextPeriod() {
    switch (state.selectedPeriod) {
      case 'Day':
        _recompute(
          anchorDate: state.anchorDate.add(const Duration(days: 1)),
          clearSelectedDay: true,
        );
        break;
      case 'Month':
        _recompute(
          anchorDate: _shiftMonth(state.anchorDate, 1),
          clearSelectedDay: true,
        );
        break;
      case 'Year':
        _recompute(
          anchorDate: _shiftYear(state.anchorDate, 1),
          clearSelectedDay: true,
          clearSelectedMonth: true,
        );
        break;
      case 'Week':
      default:
        nextWeek();
        break;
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

  void setSearchQuery(String query) {
    _recompute(searchQuery: query.trim());
  }
}

final activityControllerProvider =
    StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  final repo = ref.watch(activityRepositoryProvider);
  return ActivityNotifier(repo, ref);
});
