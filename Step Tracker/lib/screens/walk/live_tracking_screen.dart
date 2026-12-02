import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors_extension.dart';
import '../../models/walk_session.dart';
import '../../providers/walk_provider.dart';
import '../../services/walk_service.dart';
import '../../widgets/live_map_card.dart';
import 'walk_summary_screen.dart';

class LiveTrackingScreen extends ConsumerStatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  ConsumerState<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends ConsumerState<LiveTrackingScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _confirmStopWorkout() {
    final act = ref.read(activeWalkStreamProvider).value;
    if (act == null) return;

    final colors = context.appColors;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: colors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.cardBorder),
          ),
          title: Text(
            'Finish Workout?',
            style: TextStyle(
              color: colors.textPrimary,
              fontFamily: 'Outfit',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to stop and record this workout in StepTracker history?',
            style: TextStyle(
              color: colors.textSecondary,
              fontFamily: 'Inter',
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();

                setState(() {
                  _isSaving = true;
                });

                final walkService = ref.read(walkServiceProvider);
                final snapshot = walkService.currentSession;

                await walkService.stopWalk();

                if (!context.mounted) return;

                if (snapshot != null) {
                  final completedSession = snapshot.copyWith(
                    trackingStatus: TrackingStatus.completed,
                    endTime: DateTime.now(),
                  );
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) =>
                          WalkSummaryScreen(activity: completedSession),
                    ),
                  );
                } else {
                  Navigator.of(context).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.periodSelectedBg,
                foregroundColor: colors.periodSelectedText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Save Workout',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final walkService = ref.watch(walkServiceProvider);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return StreamBuilder<WalkSession?>(
      stream: walkService.localSessionStream,
      initialData: walkService.currentSession,
      builder: (context, snapshot) {
        final walkSession = snapshot.data;

        if (_isSaving) {
          return Scaffold(
            backgroundColor: colors.background,
            body: Container(
              decoration: BoxDecoration(
                color: colors.hasGradientBackground ? null : colors.background,
                gradient: colors.hasGradientBackground
                    ? LinearGradient(
                        colors: [
                          colors.background,
                          colors.backgroundGradientEnd,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Saving Workout...',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontFamily: 'Outfit',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (walkSession == null) {
          return Scaffold(
            backgroundColor: colors.background,
            body: Container(
              decoration: BoxDecoration(
                color: colors.hasGradientBackground ? null : colors.background,
                gradient: colors.hasGradientBackground
                    ? LinearGradient(
                        colors: [
                          colors.background,
                          colors.backgroundGradientEnd,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        strokeWidth: 4.5,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Locating GPS Signal...',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Outfit',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Establishing connection with satellite sensors...',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontFamily: 'Inter',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final act = walkSession;
        final isPaused = act.trackingStatus == TrackingStatus.paused;

        return Scaffold(
          backgroundColor: colors.background,
          body: Stack(
            children: [
              // 1. Full Screen Map
              Positioned.fill(
                bottom: 290,
                child: LiveMapCard(
                  points: act.route,
                  height: double.infinity,
                  interactive: true,
                  embedded: true,
                ),
              ),

              // Map Header Details (GPS Status & Dismiss button)
              Positioned(
                top: 50,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colors.homeMapOverlayBarBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colors.homeMapOverlayBarBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.gps_fixed_rounded,
                            color: accent,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'WALK',
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontFamily: 'Outfit',
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Discard Button
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: colors.cardBackground,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                              side: BorderSide(color: colors.cardBorder),
                            ),
                            title: Text(
                              'Discard Workout?',
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: Text(
                              'This will delete all telemetry records collected for this workout.',
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontFamily: 'Inter',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(color: colors.textSecondary),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await ref
                                      .read(walkServiceProvider)
                                      .stopWalk();
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                  }
                                },
                                child: const Text(
                                  'Discard',
                                  style: TextStyle(
                                    color: Color(0xFFEF4444),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.homeMapOverlayBarBg,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.homeMapOverlayBarBorder,
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: colors.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Pause Overlay Screen
              if (isPaused)
                Positioned.fill(
                  bottom: 290,
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.65),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pause_circle_filled_rounded,
                            size: 84,
                            color: colors.limeAccent,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Workout Paused',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'GPS tracking is suspended temporarily.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontFamily: 'Inter',
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // 2. Sliding Metrics Sheet
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.cardBackground,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: colors.cardBorder,
                        width: colors.cardBorderWidth,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.45 : 0.12,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Distance & Duration
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'DISTANCE',
                                      style: TextStyle(
                                        color: colors.textSecondary,
                                        fontFamily: 'Inter',
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            act.distanceKm.toStringAsFixed(2),
                                            style: TextStyle(
                                              fontFamily: 'Outfit',
                                              fontWeight: FontWeight.w900,
                                              fontSize: 40,
                                              color: colors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'km',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Outfit',
                                              fontSize: 16,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'DURATION',
                                      style: TextStyle(
                                        color: colors.textSecondary,
                                        fontFamily: 'Inter',
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        act.durationString,
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontWeight: FontWeight.w900,
                                          fontSize: 40,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

                          // Row of Metrics
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSubMetric(colors, 'Steps', '${act.steps}'),
                              _buildSubMetric(
                                colors,
                                'Calories',
                                '${act.calories} kcal',
                              ),
                              _buildSubMetric(
                                colors,
                                'Avg Speed',
                                '${act.avgSpeedKmH.toStringAsFixed(1)} km/h',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildSubMetric(
                                colors,
                                'Current Pace',
                                '${act.currentPaceString} /km',
                              ),
                              _buildSubMetric(
                                colors,
                                'Avg Pace',
                                '${act.paceString} /km',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Controls Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (!isPaused)
                                GestureDetector(
                                  onTap: () => ref
                                      .read(walkServiceProvider)
                                      .pauseWalk(),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: colors.periodSelectedBg,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.pause_rounded,
                                      color: colors.periodSelectedText,
                                      size: 28,
                                    ),
                                  ),
                                )
                              else
                                GestureDetector(
                                  onTap: () => ref
                                      .read(walkServiceProvider)
                                      .resumeWalk(),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: colors.softGreenFill,
                                      shape: BoxShape.circle,
                                      border:
                                          Border.all(color: accent, width: 2),
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      color: accent,
                                      size: 28,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 32),
                              // Stop button
                              GestureDetector(
                                onTap: _confirmStopWorkout,
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.stop_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubMetric(
    AppColorsExtension colors,
    String label,
    String value,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Outfit',
            fontSize: 15,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: colors.textSecondary,
            fontFamily: 'Inter',
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
