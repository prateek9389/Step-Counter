import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors_extension.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';
import '../../models/daily_stat.dart';
import '../../models/reward_history.dart';
import '../../models/walk_session.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/reward_provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/step_provider.dart';
import '../../providers/walk_provider.dart';
import '../ai_coach/ai_coach_screen.dart';

class WeeklyAnalyticsScreen extends ConsumerStatefulWidget {
  const WeeklyAnalyticsScreen({super.key});

  @override
  ConsumerState<WeeklyAnalyticsScreen> createState() =>
      _WeeklyAnalyticsScreenState();
}

class _WeeklyAnalyticsScreenState
    extends ConsumerState<WeeklyAnalyticsScreen> {
  String _selectedPeriod = 'Week';
  int _selectedIndex = -1;

  List<int> _steps = [];
  List<double> _distance = [];
  List<int> _calories = [];
  List<int> _actMin = [];
  List<String> _days = [];
  List<int> _dates = [];
  List<String> _dayNames = [];
  int _prevTotal = 0;
  List<WalkSession> _walks = [];
  Map<String, DailyStat> _allStatsMap = {};
  DateTime _referenceDate = DateTime.now();

  int get _totalSteps => _steps.fold(0, (a, b) => a + b);
  double get _totalDist => _distance.fold(0.0, (a, b) => a + b);
  int get _totalCal => _calories.fold(0, (a, b) => a + b);
  int get _totalActMin => _actMin.fold(0, (a, b) => a + b);
  double get _pctChange =>
      _prevTotal > 0 ? ((_totalSteps - _prevTotal) / _prevTotal) * 100 : 100.0;

  void _computeStats(int dailyGoal) {
    final statsList = ref.watch(allDailyStatsStreamProvider).value ?? [];
    _walks = ref.watch(walkHistoryStreamProvider).value ?? [];

    _allStatsMap = {};
    for (final s in statsList) {
      _allStatsMap['${s.date.year}-${s.date.month}-${s.date.day}'] = s;
    }

    final actualNow = DateTime.now();
    final todayKey = '${actualNow.year}-${actualNow.month}-${actualNow.day}';
    final stepState = ref.watch(stepProvider);

    // Override today's entry in _allStatsMap with real-time app state
    _allStatsMap[todayKey] = DailyStat(
      dateId: todayKey,
      uid: '',
      date: actualNow,
      steps: stepState.todaySteps,
      distanceKm: stepState.todayDistanceKm,
      calories: stepState.todayCalories,
      activeMinutes: stepState.activeMinutes,
      walkingTimeSeconds: stepState.activeMinutes * 60,
      goalCompleted: stepState.todaySteps >= dailyGoal,
      hourlySteps: stepState.hourlySteps,
      walkingStatus: stepState.walkingStatus,
    );

    final now = _referenceDate;

    int numPoints = 7;
    if (_selectedPeriod == 'Day') {
      numPoints = 1;
    } else if (_selectedPeriod == 'Month') {
      numPoints = 4;
    } else if (_selectedPeriod == 'Year') {
      numPoints = 12;
    }

    _steps = List.filled(numPoints, 0);
    _distance = List.filled(numPoints, 0.0);
    _calories = List.filled(numPoints, 0);
    _actMin = List.filled(numPoints, 0);
    _days = List.filled(numPoints, '');
    _dates = List.filled(numPoints, 0);
    _dayNames = List.filled(numPoints, '');

    _prevTotal = 0;

    if (_selectedPeriod == 'Day') {
      _days[0] = DateFormat('E').format(now);
      _dates[0] = now.day;
      _dayNames[0] = DateFormat('EEEE').format(now);
      final k = '${now.year}-${now.month}-${now.day}';
      if (_allStatsMap.containsKey(k)) {
        final s = _allStatsMap[k]!;
        _steps[0] = s.steps;
        _distance[0] = s.distanceKm;
        _calories[0] = s.calories;
        _actMin[0] = s.activeMinutes;
      }
      final yesterday = now.subtract(const Duration(days: 1));
      final yK = '${yesterday.year}-${yesterday.month}-${yesterday.day}';
      if (_allStatsMap.containsKey(yK)) _prevTotal = _allStatsMap[yK]!.steps;
      _selectedIndex = 0;
    } else if (_selectedPeriod == 'Week') {
      for (int i = 0; i < 7; i++) {
        final date = now.subtract(Duration(days: 6 - i));
        _days[i] = DateFormat('E').format(date);
        _dates[i] = date.day;
        _dayNames[i] = DateFormat('EEEE').format(date);
        final k = '${date.year}-${date.month}-${date.day}';
        if (_allStatsMap.containsKey(k)) {
          final s = _allStatsMap[k]!;
          _steps[i] = s.steps;
          _distance[i] = s.distanceKm;
          _calories[i] = s.calories;
          _actMin[i] = s.activeMinutes;
        }
      }
      for (int i = 0; i < 7; i++) {
        final date = now.subtract(Duration(days: 13 - i));
        final k = '${date.year}-${date.month}-${date.day}';
        if (_allStatsMap.containsKey(k)) _prevTotal += _allStatsMap[k]!.steps;
      }
      if (_selectedIndex < 0 || _selectedIndex > 6) _selectedIndex = 6;
    } else if (_selectedPeriod == 'Month') {
      for (int i = 0; i < 4; i++) {
        final endDate = now.subtract(Duration(days: (3 - i) * 7));
        final startDate = endDate.subtract(const Duration(days: 6));
        _days[i] = 'W${i + 1}';
        _dates[i] = endDate.day;
        _dayNames[i] = 'Week of ${DateFormat('MMM d').format(startDate)}';

        for (int d = 0; d < 7; d++) {
          final date = startDate.add(Duration(days: d));
          final k = '${date.year}-${date.month}-${date.day}';
          if (_allStatsMap.containsKey(k)) {
            final s = _allStatsMap[k]!;
            _steps[i] += s.steps;
            _distance[i] += s.distanceKm;
            _calories[i] += s.calories;
            _actMin[i] += s.activeMinutes;
          }
        }
      }
      for (int d = 0; d < 28; d++) {
        final date = now.subtract(Duration(days: 28 + d));
        final k = '${date.year}-${date.month}-${date.day}';
        if (_allStatsMap.containsKey(k)) _prevTotal += _allStatsMap[k]!.steps;
      }
      if (_selectedIndex < 0 || _selectedIndex > 3) _selectedIndex = 3;
    } else if (_selectedPeriod == 'Year') {
      for (int i = 0; i < 12; i++) {
        final m = DateTime(now.year, now.month - (11 - i), 1);
        _days[i] = DateFormat('MMM').format(m);
        _dates[i] = m.month;
        _dayNames[i] = DateFormat('MMMM yyyy').format(m);

        _allStatsMap.forEach((k, s) {
          if (s.date.year == m.year && s.date.month == m.month) {
            _steps[i] += s.steps;
            _distance[i] += s.distanceKm;
            _calories[i] += s.calories;
            _actMin[i] += s.activeMinutes;
          }
        });
      }
      for (int mOffset = 0; mOffset < 12; mOffset++) {
        final m = DateTime(now.year - 1, now.month - mOffset, 1);
        _allStatsMap.forEach((k, s) {
          if (s.date.year == m.year && s.date.month == m.month) {
            _prevTotal += s.steps;
          }
        });
      }
      if (_selectedIndex < 0 || _selectedIndex > 11) _selectedIndex = 11;
    }
  }

  String _fmtDur(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  String _pace(int mins, double km) {
    if (km <= 0 || mins <= 0) return '0:00';
    final p = mins / km;
    return '${p.toInt()}:${((p - p.toInt()) * 60).toInt().toString().padLeft(2, '0')}';
  }

  String _periodRangeLabel() {
    if (_selectedPeriod == 'Day') {
      return DateFormat('d MMM yyyy').format(_referenceDate);
    }
    if (_selectedPeriod == 'Week') {
      return '${DateFormat('d MMM').format(_referenceDate.subtract(const Duration(days: 6)))} - ${DateFormat('d MMM yyyy').format(_referenceDate)}';
    }
    if (_selectedPeriod == 'Month') {
      return '${DateFormat('d MMM').format(_referenceDate.subtract(const Duration(days: 27)))} - ${DateFormat('d MMM yyyy').format(_referenceDate)}';
    }
    return '${DateFormat('MMM yyyy').format(DateTime(_referenceDate.year, _referenceDate.month - 11, 1))} - ${DateFormat('MMM yyyy').format(_referenceDate)}';
  }

  Future<void> _pickReferenceDate(
    BuildContext context,
    AppColorsExtension colors,
    bool isDark,
  ) async {
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _referenceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: accent,
                    onPrimary: colors.periodSelectedText,
                    surface: colors.cardBackground,
                  )
                : ColorScheme.light(
                    primary: accent,
                    onPrimary: Colors.white,
                    surface: colors.cardBackground,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _referenceDate) {
      setState(() {
        _referenceDate = picked;
        _selectedIndex = -1;
      });
    }
  }

  BoxDecoration _cardDecoration(AppColorsExtension colors, bool isDark) {
    return BoxDecoration(
      color: colors.cardBackground,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: colors.cardBorder,
        width: colors.cardBorderWidth,
      ),
      boxShadow: isDark ? null : colors.cardShadow,
    );
  }

  Color _primaryAccent(AppColorsExtension colors, bool isDark) {
    return isDark ? colors.limeAccent : colors.primaryDarkGreenStart;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dailyGoal = ref.watch(dailyStepGoalProvider);
    final safeGoal = dailyGoal > 0 ? dailyGoal : 10000;
    _computeStats(safeGoal);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.light,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: colors.bottomNavBg,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      child: Scaffold(
        backgroundColor: colors.background,
        body: Container(
          decoration: BoxDecoration(
            color: colors.hasGradientBackground ? null : colors.background,
            gradient: colors.hasGradientBackground
                ? LinearGradient(
                    colors: [colors.background, colors.backgroundGradientEnd],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
          ),
          child: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildHeader(context, colors, isDark),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTabs(colors),
                        const SizedBox(height: 18),
                        _buildSummaryGrid(colors, isDark, safeGoal),
                        if (_selectedPeriod != 'Day') ...[
                          const SizedBox(height: 18),
                          _buildStepsChart(colors, isDark, safeGoal),
                        ],
                        const SizedBox(height: 18),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 600) {
                              return Column(
                                children: [
                                  _buildDailyDetails(colors, isDark, safeGoal),
                                  const SizedBox(height: 18),
                                  _buildWeeklyTrends(colors, isDark),
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildDailyDetails(
                                    colors,
                                    isDark,
                                    safeGoal,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _buildWeeklyTrends(colors, isDark),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        _buildBestPerformance(colors, isDark),
                        const SizedBox(height: 18),
                        _buildAiCoach(colors, isDark),
                        const SizedBox(height: 18),
                        _buildChallengesRewards(colors, isDark),
                        const SizedBox(height: 18),
                        _buildRecentWalks(colors, isDark),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppColorsExtension colors,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          Material(
            color: colors.circleButtonBg,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: isDark
                      ? Border.all(
                          color: colors.cardBorder,
                          width: 1,
                        )
                      : null,
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: colors.circleButtonIcon,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _pickReferenceDate(context, colors, isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$_selectedPeriod Progress',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        fontFamily: 'Outfit',
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          _periodRangeLabel(),
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 13,
                            fontFamily: 'Inter',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: colors.homeHeaderBtnBg,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pickReferenceDate(context, colors, isDark),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.homeHeaderBtnBorder,
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: colors.homeHeaderBtnIcon,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── TABS ────────────────────────────────────────────────────
  Widget _buildTabs(AppColorsExtension colors) {
    const tabs = ['Day', 'Week', 'Month', 'Year'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.periodSelectorBg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
      ),
      child: Row(
        children: tabs.map((t) {
          final selected = t == _selectedPeriod;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                _selectedPeriod = t;
                _selectedIndex = -1;
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color:
                      selected ? colors.periodSelectedBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: colors.periodSelectedBg
                                .withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    t,
                    style: TextStyle(
                      color: selected
                          ? colors.periodSelectedText
                          : colors.periodUnselectedText,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── SUMMARY GRID ────────────────────────────────────────────
  Widget _buildSummaryGrid(
    AppColorsExtension colors,
    bool isDark,
    int dailyGoal,
  ) {
    final accent = _primaryAccent(colors, isDark);
    final periodTarget = _selectedPeriod == 'Day'
        ? dailyGoal
        : (_selectedPeriod == 'Week'
            ? dailyGoal * 7
            : (_selectedPeriod == 'Month' ? dailyGoal * 28 : dailyGoal * 365));
    final stepGoalRatio =
        periodTarget > 0 ? (_totalSteps / periodTarget).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                colors: colors,
                isDark: isDark,
                icon: Icons.directions_walk_rounded,
                accentColor: accent,
                holderBg: isDark
                    ? colors.softGreenFill
                    : colors.profileDiagnosticHeightIconHolder,
                title: 'Total Steps',
                value: NumberFormat('#,###').format(_totalSteps),
                unit: '',
                subtitle:
                    '${_pctChange >= 0 ? '+' : ''}${_pctChange.toStringAsFixed(1)}% vs last ${_selectedPeriod.toLowerCase()}',
                isSteps: true,
                stepProgress: stepGoalRatio,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                colors: colors,
                isDark: isDark,
                icon: Icons.location_on_rounded,
                accentColor: colors.homeStatDistanceIcon,
                holderBg: colors.profileDiagnosticAgeGenderIconHolder,
                title: 'Distance',
                value: _totalDist.toStringAsFixed(1),
                unit: 'km',
                subtitle: 'Based on daily stats',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                colors: colors,
                isDark: isDark,
                icon: Icons.local_fire_department_rounded,
                accentColor: colors.homeStatCaloriesIcon,
                holderBg: colors.statTileStreakTint,
                title: 'Calories',
                value: NumberFormat('#,###').format(_totalCal),
                unit: 'kcal',
                subtitle: 'Based on daily stats',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                colors: colors,
                isDark: isDark,
                icon: Icons.timer_outlined,
                accentColor: colors.homeStatActiveTimeIcon,
                holderBg: colors.softGreenFill,
                title: 'Active Time',
                value: _fmtDur(_totalActMin),
                unit: '',
                subtitle: 'Based on daily stats',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard({
    required AppColorsExtension colors,
    required bool isDark,
    required IconData icon,
    required Color accentColor,
    required Color holderBg,
    required String title,
    required String value,
    required String unit,
    required String subtitle,
    bool isSteps = false,
    double stepProgress = 0.0,
  }) {
    final trackColor =
        isDark ? colors.homeStepsProgressBarTrack : const Color(0xFFE2E8F0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(colors, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: holderBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accentColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
              color: colors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Inter',
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (isSteps) ...[
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
                color: accentColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: stepProgress > 0 ? stepProgress : 0.08,
                backgroundColor: trackColor,
                valueColor: AlwaysStoppedAnimation(colors.limeAccent),
                minHeight: 5,
              ),
            ),
          ] else
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                fontFamily: 'Inter',
                color: subtitle.contains('+')
                    ? colors.homeStatActiveTimeIcon
                    : colors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  // ── STEPS CHART ─────────────────────────────────────────────
  Widget _buildStepsChart(
    AppColorsExtension colors,
    bool isDark,
    int dailyGoal,
  ) {
    if (_steps.isEmpty) return const SizedBox.shrink();

    final accent = _primaryAccent(colors, isDark);
    final maxStepsInData = _steps.reduce((a, b) => a > b ? a : b);
    final chartMaxY = (maxStepsInData > dailyGoal ? maxStepsInData * 1.25 : dailyGoal * 1.4)
        .clamp(12000.0, 100000.0)
        .toDouble();

    final barGroups = List.generate(_steps.length, (i) {
      final isSelected = i == _selectedIndex;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: _steps[i].toDouble(),
            width: _steps.length > 8 ? 14 : 20,
            gradient: isSelected
                ? colors.homeWeeklyBarHighlight
                : LinearGradient(
                    colors: [
                      colors.homeWeeklyBarNormal,
                      colors.homeWeeklyBarNormal.withValues(alpha: 0.45),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(6),
            ),
          ),
        ],
      );
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(colors, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Steps Overview',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Steps',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Inter',
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 14,
                        height: 1.5,
                        color: colors.textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Goal ${NumberFormat('#,###').format(dailyGoal)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Inter',
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: chartMaxY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchCallback: (event, response) {
                    if (event is FlTapUpEvent && response?.spot != null) {
                      setState(
                        () => _selectedIndex =
                            response!.spot!.touchedBarGroupIndex,
                      );
                    }
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => colors.homeTooltipBg,
                    tooltipMargin: 6,
                    getTooltipItem: (group, gi, rod, ri) {
                      final isHighest = _steps[group.x] == maxStepsInData &&
                          maxStepsInData > 0;
                      return BarTooltipItem(
                        isHighest ? '👑 ' : '',
                        TextStyle(
                          color: colors.homeTooltipText,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: NumberFormat('#,###').format(rod.toY.toInt()),
                            style: TextStyle(
                              color: colors.homeTooltipText,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              fontSize: 11,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i < 0 || i >= _steps.length) {
                          return const SizedBox.shrink();
                        }
                        final isSelected = i == _selectedIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _days[i],
                            style: TextStyle(
                              color: isSelected
                                  ? accent
                                  : colors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontFamily: 'Inter',
                              fontSize: _steps.length > 8 ? 9.5 : 11,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: (chartMaxY / 3).roundToDouble(),
                      getTitlesWidget: (v, _) {
                        if (v == 0) return _yLabel('0', colors);
                        if (v >= 1000) {
                          return _yLabel('${(v / 1000).round()}K', colors);
                        }
                        return _yLabel('${v.toInt()}', colors);
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (chartMaxY / 3).roundToDouble(),
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: colors.cardBorder,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    if (dailyGoal <= chartMaxY)
                      HorizontalLine(
                        y: dailyGoal.toDouble(),
                        color: colors.textMuted,
                        strokeWidth: 1.5,
                        dashArray: [6, 4],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _yLabel(String t, AppColorsExtension colors) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Text(
          t,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 10.5,
            fontFamily: 'Inter',
            color: colors.textSecondary,
          ),
        ),
      );

  // ── DAILY DETAILS ───────────────────────────────────────────
  Widget _buildDailyDetails(
    AppColorsExtension colors,
    bool isDark,
    int dailyGoal,
  ) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final accent = _primaryAccent(colors, isDark);
    final i = _selectedIndex;
    final steps = _steps[i];
    final dist = _distance[i];
    final cal = _calories[i];
    final mins = _actMin[i];
    final paceStr = _pace(mins, dist);
    final speed =
        mins > 0 ? (dist / (mins / 60.0)).toStringAsFixed(1) : '0.0';
    final goalDone = steps >= dailyGoal;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(colors, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Period Details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.periodSelectedBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      _selectedPeriod == 'Year'
                          ? 'MTH'
                          : _selectedPeriod == 'Month'
                              ? 'WK'
                              : 'DAY',
                      style: TextStyle(
                        color: colors.periodSelectedText.withValues(alpha: 0.8),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                      ),
                    ),
                    Text(
                      '${_dates[i]}',
                      style: TextStyle(
                        color: colors.periodSelectedText,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dayNames[i],
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _selectedPeriod == 'Week' || _selectedPeriod == 'Day'
                          ? 'Selected $_selectedPeriod'
                          : 'Summary',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'Inter',
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => setState(() {
                  if (_selectedIndex > 0) _selectedIndex--;
                }),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.circleButtonBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: colors.circleButtonIcon,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => setState(() {
                  if (_selectedIndex < _steps.length - 1) _selectedIndex++;
                }),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.circleButtonBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.circleButtonIcon,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _dRow(
            colors,
            Icons.directions_walk_rounded,
            accent,
            'Steps',
            NumberFormat('#,###').format(steps),
            '',
          ),
          _dRow(
            colors,
            Icons.location_on_rounded,
            colors.homeStatDistanceIcon,
            'Distance',
            dist.toStringAsFixed(1),
            'km',
          ),
          _dRow(
            colors,
            Icons.local_fire_department_rounded,
            colors.homeStatCaloriesIcon,
            'Calories',
            '$cal',
            'kcal',
          ),
          _dRow(
            colors,
            Icons.timer_outlined,
            colors.homeStatActiveTimeIcon,
            'Active Time',
            _fmtDur(mins),
            '',
          ),
          _dRow(
            colors,
            Icons.speed_rounded,
            accent,
            'Avg. Pace',
            paceStr,
            'min/km',
          ),
          _dRow(
            colors,
            Icons.speed_outlined,
            accent,
            'Avg. Speed',
            speed,
            'km/h',
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: colors.homeStatActiveTimeIcon,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Goal',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13,
                          fontFamily: 'Inter',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    goalDone
                        ? Icons.check_circle_rounded
                        : Icons.pending_actions_rounded,
                    color: goalDone
                        ? colors.homeStatActiveTimeIcon
                        : colors.coinGold,
                    size: 15,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    goalDone ? 'Completed' : 'Pending',
                    style: TextStyle(
                      color: goalDone
                          ? colors.homeStatActiveTimeIcon
                          : colors.coinGold,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dRow(
    AppColorsExtension colors,
    IconData icon,
    Color color,
    String label,
    String value,
    String unit,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 15),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12.5,
                      fontFamily: 'Inter',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 3),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ── WEEKLY TRENDS ───────────────────────────────────────────
  Widget _buildWeeklyTrends(AppColorsExtension colors, bool isDark) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final accent = _primaryAccent(colors, isDark);
    final totalDays = _selectedPeriod == 'Day'
        ? 1
        : (_selectedPeriod == 'Month'
            ? 28
            : (_selectedPeriod == 'Year' ? 365 : 7));
    final avgSteps = (_steps.fold(0, (a, b) => a + b) / totalDays).round();
    final avgDist = _totalDist / totalDays;
    final avgCal = (_calories.fold(0, (a, b) => a + b) / totalDays).round();
    final avgMins = _totalActMin / totalDays;
    final paceStr = _pace(avgMins.round(), avgDist);
    final speedStr =
        avgMins > 0 ? (avgDist / (avgMins / 60.0)).toStringAsFixed(1) : '0.0';

    // Comparison spots
    final curSpots = List.generate(
      _steps.length,
      (i) => FlSpot(i.toDouble(), _steps[i].toDouble()),
    );
    final prevSpots = List.generate(
      _steps.length,
      (i) => FlSpot(i.toDouble(), (_prevTotal / _steps.length).toDouble()),
    );
    double maxVal =
        _steps.isEmpty ? 0 : _steps.reduce((a, b) => a > b ? a : b).toDouble();
    final prevAvg = _steps.isNotEmpty ? _prevTotal / _steps.length : 0.0;
    if (prevAvg > maxVal) maxVal = prevAvg;
    if (maxVal == 0) maxVal = 100;
    final maxY = maxVal * 1.3;

    return Column(
      children: [
        // Averages card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _cardDecoration(colors, isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_selectedPeriod Trends',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              _dRow(
                colors,
                Icons.directions_walk_rounded,
                accent,
                'Avg. Steps',
                NumberFormat('#,###').format(avgSteps),
                '',
              ),
              _dRow(
                colors,
                Icons.location_on_rounded,
                colors.homeStatDistanceIcon,
                'Avg. Distance',
                avgDist.toStringAsFixed(1),
                'km',
              ),
              _dRow(
                colors,
                Icons.local_fire_department_rounded,
                colors.homeStatCaloriesIcon,
                'Avg. Calories',
                '$avgCal',
                'kcal',
              ),
              _dRow(
                colors,
                Icons.speed_rounded,
                accent,
                'Avg. Pace',
                paceStr,
                'min/km',
              ),
              _dRow(
                colors,
                Icons.speed_outlined,
                accent,
                'Avg. Speed',
                speedStr,
                'km/h',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Comparison card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _cardDecoration(colors, isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This $_selectedPeriod vs Last $_selectedPeriod',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'This $_selectedPeriod',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'Inter',
                            color: colors.textSecondary,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            NumberFormat('#,###').format(_totalSteps),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Icon(
                        _pctChange >= 0
                            ? Icons.arrow_drop_up_rounded
                            : Icons.arrow_drop_down_rounded,
                        color: _pctChange >= 0
                            ? colors.homeStatActiveTimeIcon
                            : const Color(0xFFEF4444),
                        size: 24,
                      ),
                      Text(
                        '${_pctChange.abs().toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Outfit',
                          color: _pctChange >= 0
                              ? colors.homeStatActiveTimeIcon
                              : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Last $_selectedPeriod',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'Inter',
                            color: colors.textSecondary,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            NumberFormat('#,###').format(_prevTotal),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_steps.length > 1) ...[
                const SizedBox(height: 14),
                SizedBox(
                  height: 64,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: (_steps.length - 1).toDouble(),
                      minY: 0,
                      maxY: maxY,
                      lineBarsData: [
                        LineChartBarData(
                          spots: prevSpots,
                          isCurved: true,
                          color: colors.textMuted.withValues(alpha: 0.35),
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                        ),
                        LineChartBarData(
                          spots: curSpots,
                          isCurved: true,
                          color: accent,
                          barWidth: 2.5,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (_, _, _, _) =>
                                FlDotCirclePainter(
                              radius: 3,
                              color: colors.cardBackground,
                              strokeWidth: 1.8,
                              strokeColor: accent,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                accent.withValues(alpha: 0.25),
                                accent.withValues(alpha: 0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── BEST PERFORMANCE ────────────────────────────────────────
  Widget _buildBestPerformance(AppColorsExtension colors, bool isDark) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final accent = _primaryAccent(colors, isDark);

    DailyStat? bestSteps, bestDist, bestCal;
    for (final stat in _allStatsMap.values) {
      if (bestSteps == null || stat.steps > bestSteps.steps) bestSteps = stat;
      if (bestDist == null || stat.distanceKm > bestDist.distanceKm) {
        bestDist = stat;
      }
      if (bestCal == null || stat.calories > bestCal.calories) bestCal = stat;
    }

    final bdName = bestSteps != null && bestSteps.steps > 0
        ? DateFormat('EEEE').format(bestSteps.date)
        : '-';
    final bdVal = bestSteps != null && bestSteps.steps > 0
        ? '${NumberFormat('#,###').format(bestSteps.steps)} steps'
        : '-';
    final ldName = bestDist != null && bestDist.distanceKm > 0
        ? '${bestDist.distanceKm.toStringAsFixed(1)} km'
        : '-';
    final ldSub = bestDist != null && bestDist.distanceKm > 0
        ? DateFormat('EEEE').format(bestDist.date)
        : '-';
    final mcName = bestCal != null && bestCal.calories > 0
        ? '${bestCal.calories} kcal'
        : '-';
    final mcSub = bestCal != null && bestCal.calories > 0
        ? DateFormat('EEEE').format(bestCal.date)
        : '-';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(colors, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.statTileBadgesTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: colors.coinGold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Best Performance',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _perfItem(
                            'Best Day',
                            bdName,
                            bdVal,
                            colors,
                            accent,
                          ),
                        ),
                        _perfDiv(colors),
                        Expanded(
                          child: _perfItem(
                            'Longest Walk',
                            ldName,
                            ldSub,
                            colors,
                            colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _perfItem(
                            'Most Calories',
                            mcName,
                            mcSub,
                            colors,
                            colors.textSecondary,
                          ),
                        ),
                        _perfDiv(colors),
                        Expanded(
                          child: _perfItem(
                            'Fastest Pace',
                            '-',
                            '-',
                            colors,
                            colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _perfItem(
                      'Best Day',
                      bdName,
                      bdVal,
                      colors,
                      accent,
                    ),
                  ),
                  _perfDiv(colors),
                  Expanded(
                    child: _perfItem(
                      'Longest Walk',
                      ldName,
                      ldSub,
                      colors,
                      colors.textSecondary,
                    ),
                  ),
                  _perfDiv(colors),
                  Expanded(
                    child: _perfItem(
                      'Most Calories',
                      mcName,
                      mcSub,
                      colors,
                      colors.textSecondary,
                    ),
                  ),
                  _perfDiv(colors),
                  Expanded(
                    child: _perfItem(
                      'Fastest Pace',
                      '-',
                      '-',
                      colors,
                      colors.textSecondary,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _perfDiv(AppColorsExtension colors) => Container(
        width: 1,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: colors.verticalDividerColor,
      );

  Widget _perfItem(
    String title,
    String value,
    String sub,
    AppColorsExtension colors,
    Color subColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontFamily: 'Inter',
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: 'Outfit',
            color: colors.textPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
            color: subColor,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ── AI COACH ────────────────────────────────────────────────
  Widget _buildAiCoach(AppColorsExtension colors, bool isDark) {
    final accent = _primaryAccent(colors, isDark);

    return Material(
      color: colors.challengeDailyCardBg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
      ),
      elevation: isDark ? 0 : 2,
      shadowColor: const Color(0x0C0B2A17),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AiCoachScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.softGreenFill,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.cardBorder,
                    width: 1,
                  ),
                ),
                child: Image.asset(
                  'assets/images/robot_coach.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.smart_toy_rounded,
                    color: accent,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Coach',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Inter',
                          color: colors.textSecondary,
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(text: 'Excellent work! You walked '),
                          TextSpan(
                            text:
                                '${_pctChange.abs().toStringAsFixed(0)}% ${_pctChange >= 0 ? "more" : "less"}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                          TextSpan(
                            text:
                                ' than last ${_selectedPeriod.toLowerCase()}.\nKeep up the great work and stay consistent to reach your goals!',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colors.circleButtonBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.circleButtonIcon,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── CHALLENGES & REWARDS ────────────────────────────────────
  Widget _buildChallengesRewards(AppColorsExtension colors, bool isDark) {
    final accent = _primaryAccent(colors, isDark);
    final trackColor =
        isDark ? colors.homeStepsProgressBarTrack : const Color(0xFFE2E8F0);
    final double prog = (_totalDist / 50.0).clamp(0.0, 1.0);
    final String progPct = '${(prog * 100).toInt()}%';

    final challengesCard = Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(colors, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.statTileChallengesTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.flag_rounded,
                  color: accent,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Weekly Challenges',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text('🏅', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Walk 50 km',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: prog,
                        backgroundColor: trackColor,
                        valueColor: AlwaysStoppedAnimation(colors.limeAccent),
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_totalDist.toStringAsFixed(1)} / 50 km',
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'Inter',
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                progPct,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '🎁 Reward: 🪙 300 Coins',
            style: TextStyle(
              fontSize: 11.5,
              fontFamily: 'Inter',
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );

    final historyAsync = ref.watch(rewardHistoryStreamProvider);
    int periodCoins = 0;
    int periodXp = 0;
    String? latestBadgeTitle;

    if (historyAsync.hasValue && historyAsync.value != null) {
      final now = DateTime.now();
      DateTime startDate;
      if (_selectedPeriod == 'Day') {
        startDate = DateTime(now.year, now.month, now.day);
      } else if (_selectedPeriod == 'Week') {
        startDate = now.subtract(const Duration(days: 7));
      } else if (_selectedPeriod == 'Month') {
        startDate = now.subtract(const Duration(days: 30));
      } else {
        startDate = now.subtract(const Duration(days: 365));
      }

      for (final h in historyAsync.value!) {
        if (h.timestamp.isAfter(startDate)) {
          periodCoins += h.coinsEarned.toInt();
          periodXp += h.xpEarned.toInt();
          if (h.type == RewardHistoryType.badgeEarned &&
              latestBadgeTitle == null) {
            latestBadgeTitle = h.title
                .replaceAll('Badge Unlocked: ', '')
                .replaceAll('Achievement: ', '');
          }
        }
      }
    }

    final badgeLabel = latestBadgeTitle != null
        ? latestBadgeTitle.split(' ').join('\n')
        : 'No\nBadge';

    final rewardsCard = Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(colors, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.statTileRewardsTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: colors.profileMenuReportsAccent,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Rewards Earned',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Outfit',
                    color: colors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rewardBadge('🪙', '+$periodCoins', 'Coins', colors),
              _rewardBadge('⭐', '+$periodXp', 'XP', colors),
              _rewardBadge('🏅', '', badgeLabel, colors),
            ],
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              challengesCard,
              const SizedBox(height: 14),
              rewardsCard,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: challengesCard),
            const SizedBox(width: 14),
            Expanded(child: rewardsCard),
          ],
        );
      },
    );
  }

  Widget _rewardBadge(
    String emoji,
    String value,
    String label,
    AppColorsExtension colors,
  ) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        if (value.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              fontFamily: 'Outfit',
              color: colors.textPrimary,
            ),
          ),
        ],
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            fontFamily: 'Inter',
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ── RECENT WALKS ────────────────────────────────────────────
  Widget _buildRecentWalks(AppColorsExtension colors, bool isDark) {
    final recentWalks = _walks.take(5).toList();
    if (recentWalks.isEmpty) return const SizedBox.shrink();

    final accent = _primaryAccent(colors, isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Recent Walks',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  color: colors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ref.read(dashboardTabIndexProvider.notifier).state = 1;
              },
              child: Text(
                'View All →',
                style: TextStyle(
                  color: colors.viewAllActionColor,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Outfit',
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 175,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: recentWalks.length,
            itemBuilder: (ctx, i) {
              final w = recentWalks[i];
              return Container(
                width: 170,
                margin: const EdgeInsets.only(right: 14),
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.cardBorder,
                    width: colors.cardBorderWidth,
                  ),
                  boxShadow: isDark ? null : colors.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 65,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(19),
                        ),
                        gradient: LinearGradient(
                          colors: [
                            colors.softGreenFill,
                            colors.homeMapPark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.map_rounded,
                          color: accent.withValues(alpha: 0.7),
                          size: 28,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              color: colors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${w.distanceKm.toStringAsFixed(1)} km',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Outfit',
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('d MMM, h:mm a').format(w.startTime),
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: 'Inter',
                              color: colors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
