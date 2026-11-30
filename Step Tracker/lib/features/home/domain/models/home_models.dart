class DailyStats {
  final int steps;
  final int goal;
  final int calories;
  final double distanceKm;
  final int activeMinutes;

  const DailyStats({
    this.steps = 6842,
    this.goal = 10000,
    this.calories = 312,
    this.distanceKm = 4.8,
    this.activeMinutes = 52,
  });

  double get percent => goal > 0 ? (steps / goal).clamp(0.0, 1.0) : 0.0;
  int get percentInt => (percent * 100).round();
  int get remainingSteps => (goal - steps) > 0 ? (goal - steps) : 0;

  String get formattedSteps => _formatNumber(steps);
  String get formattedGoal => _formatNumber(goal);
  String get formattedRemaining => _formatNumber(remainingSteps);

  DailyStats copyWith({
    int? steps,
    int? goal,
    int? calories,
    double? distanceKm,
    int? activeMinutes,
  }) {
    return DailyStats(
      steps: steps ?? this.steps,
      goal: goal ?? this.goal,
      calories: calories ?? this.calories,
      distanceKm: distanceKm ?? this.distanceKm,
      activeMinutes: activeMinutes ?? this.activeMinutes,
    );
  }

  static String _formatNumber(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(',');
      }
    }
    return buffer.toString().split('').reversed.join();
  }
}

class DailyStepRecord {
  final String dayName;
  final int steps;
  final bool isHighlighted;

  const DailyStepRecord({
    required this.dayName,
    required this.steps,
    this.isHighlighted = false,
  });
}

class WeeklyStats {
  final List<DailyStepRecord> weekDays;
  final int goal;
  final int bestDaySteps;

  const WeeklyStats({
    required this.weekDays,
    this.goal = 10000,
    this.bestDaySteps = 12346,
  });

  static const WeeklyStats defaultStats = WeeklyStats(
    weekDays: [
      DailyStepRecord(dayName: 'Mon', steps: 4200),
      DailyStepRecord(dayName: 'Tue', steps: 5800),
      DailyStepRecord(dayName: 'Wed', steps: 7100),
      DailyStepRecord(dayName: 'Thu', steps: 10248, isHighlighted: true),
      DailyStepRecord(dayName: 'Fri', steps: 4900),
      DailyStepRecord(dayName: 'Sat', steps: 6100),
      DailyStepRecord(dayName: 'Sun', steps: 7800),
    ],
    goal: 10000,
    bestDaySteps: 12346,
  );
}

class NextChallengeInfo {
  final String title;
  final int targetSteps;
  final int currentSteps;

  const NextChallengeInfo({
    this.title = 'Walk 12,000 steps today',
    this.targetSteps = 12000,
    this.currentSteps = 6842,
  });

  double get percent => targetSteps > 0 ? (currentSteps / targetSteps).clamp(0.0, 1.0) : 0.0;
  int get percentInt => (percent * 100).round();
}

class StreakInfo {
  final int streakDays;
  final String label;

  const StreakInfo({
    this.streakDays = 5,
    this.label = '5 Day Streak',
  });
}
