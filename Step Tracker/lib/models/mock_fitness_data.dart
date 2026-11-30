/// Mock data models for StepTracker fitness home screen.
/// Implements local mock data without backend dependencies.

class UserProfileMock {
  final String name;
  final String photoUrl;
  final bool hasUnreadNotification;
  final String motivationalSubtext;

  const UserProfileMock({
    this.name = 'Prateek Kumar',
    this.photoUrl = '',
    this.hasUnreadNotification = true,
    this.motivationalSubtext = 'Stay active, stay healthy!',
  });

  String getGreeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) {
      return 'Good Morning,';
    } else if (hour < 17) {
      return 'Good Afternoon,';
    } else {
      return 'Good Evening,';
    }
  }
}

class DailyStepsMock {
  final int currentSteps;
  final int goalSteps;

  const DailyStepsMock({
    this.currentSteps = 6842,
    this.goalSteps = 10000,
  });

  double get progress =>
      goalSteps > 0 ? (currentSteps / goalSteps).clamp(0.0, 1.0) : 0.0;

  int get remainingSteps =>
      goalSteps > currentSteps ? goalSteps - currentSteps : 0;

  int get percentage => (progress * 100).toInt();
}

class QuickStatsMock {
  final int calories;
  final double distanceKm;
  final int activeTimeMin;

  const QuickStatsMock({
    this.calories = 312,
    this.distanceKm = 4.8,
    this.activeTimeMin = 52,
  });
}

class TodayActivityMock {
  final String title;
  final String activityType;
  final double distanceKm;

  const TodayActivityMock({
    this.title = "Today's Activity",
    this.activityType = 'Walking',
    this.distanceKm = 4.8,
  });
}

class RouteSummaryMock {
  final double distanceKm;
  final int durationMin;
  final int calories;
  final bool isGpsTracked;

  const RouteSummaryMock({
    this.distanceKm = 4.8,
    this.durationMin = 52,
    this.calories = 312,
    this.isGpsTracked = true,
  });
}

class WeeklyBarDay {
  final String dayLabel;
  final int steps;
  final bool isHighlighted;

  const WeeklyBarDay({
    required this.dayLabel,
    required this.steps,
    this.isHighlighted = false,
  });
}

class WeeklyProgressMock {
  final List<WeeklyBarDay> days;
  final int goalSteps;
  final int bestDaySteps;

  const WeeklyProgressMock({
    this.days = const [
      WeeklyBarDay(dayLabel: 'Mon', steps: 4200),
      WeeklyBarDay(dayLabel: 'Tue', steps: 5600),
      WeeklyBarDay(dayLabel: 'Wed', steps: 7100),
      WeeklyBarDay(dayLabel: 'Thu', steps: 10248, isHighlighted: true),
      WeeklyBarDay(dayLabel: 'Fri', steps: 4800),
      WeeklyBarDay(dayLabel: 'Sat', steps: 6900),
      WeeklyBarDay(dayLabel: 'Sun', steps: 8400),
    ],
    this.goalSteps = 10000,
    this.bestDaySteps = 12346,
  });
}

class ChallengeMock {
  final String title;
  final String subtitle;
  final double progress;

  const ChallengeMock({
    this.title = 'Next Challenge',
    this.subtitle = 'Walk 12,000 steps today',
    this.progress = 0.57,
  });

  int get percentage => (progress * 100).toInt();
}

class StreakMock {
  final int streakDays;

  const StreakMock({
    this.streakDays = 5,
  });
}

/// Aggregate mock fitness dashboard state
class StepTrackerMockData {
  final UserProfileMock user;
  final DailyStepsMock steps;
  final QuickStatsMock stats;
  final TodayActivityMock activity;
  final RouteSummaryMock route;
  final WeeklyProgressMock weekly;
  final ChallengeMock challenge;
  final StreakMock streak;

  const StepTrackerMockData({
    this.user = const UserProfileMock(),
    this.steps = const DailyStepsMock(),
    this.stats = const QuickStatsMock(),
    this.activity = const TodayActivityMock(),
    this.route = const RouteSummaryMock(),
    this.weekly = const WeeklyProgressMock(),
    this.challenge = const ChallengeMock(),
    this.streak = const StreakMock(),
  });
}

