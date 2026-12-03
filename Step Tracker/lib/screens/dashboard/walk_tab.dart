import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' hide ActivityType;
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_colors_extension.dart';
import '../../models/walk_activity.dart';
import '../../providers/auth_provider.dart';
import '../../services/gps_service.dart';
import '../../services/permission_service.dart';
import '../../services/walk_service.dart';
import '../../widgets/common/floating_page_header.dart';

class WalkTab extends ConsumerStatefulWidget {
  const WalkTab({super.key});

  @override
  ConsumerState<WalkTab> createState() => _WalkTabState();
}

class _WalkTabState extends ConsumerState<WalkTab> {
  ActivityType _selectedType = ActivityType.outdoorWalk;

  bool _gpsOk = false;
  bool _sensorOk = false;

  @override
  void initState() {
    super.initState();
    _checkSensorStatus();
  }

  Future<void> _checkSensorStatus() async {
    try {
      final gpsEnabled = await Geolocator.isLocationServiceEnabled();
      final locPerm = await Geolocator.checkPermission();
      final activityPerm = await Permission.activityRecognition.status;

      if (!mounted) return;
      setState(() {
        _gpsOk = gpsEnabled &&
            (locPerm == LocationPermission.always ||
                locPerm == LocationPermission.whileInUse);
        _sensorOk = activityPerm.isGranted;
      });
    } catch (_) {
      // Safe fallback when platform channels are unavailable (e.g., tests)
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

    return Scaffold(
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
          bottom: false,
          child: FloatingScrollHeaderLayout(
            headerHeight: 76,
            header: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Record Workout',
                            style: TextStyle(
                              fontSize: 25,
                              fontFamily: 'Outfit',
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Select activity and start StepTracker telemetry tracking.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontFamily: 'Inter',
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.softGreenFill,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: accent.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                    ),
                    child: Icon(
                      Icons.directions_run_rounded,
                      color: accent,
                      size: 21,
                    ),
                  ),
                ],
              ),
            ),
            bodyBuilder: (context, topInset) => CustomScrollView(
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: topInset)),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20.0,
                    8.0,
                    20.0,
                    MediaQuery.paddingOf(context).bottom > 0
                        ? MediaQuery.paddingOf(context).bottom + 14.0
                        : 88.0,
                  ),
                  sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Signal and Sensor status indicators
                      Row(
                  children: [
                    Expanded(
                      child: _buildStatusCard(
                        colors: colors,
                        isDark: isDark,
                        icon: Icons.gps_fixed_rounded,
                        title: 'GPS Signal',
                        value: _gpsOk ? 'Ready' : 'Unavailable',
                        accentColor: _gpsOk
                            ? colors.homeStatActiveTimeIcon
                            : const Color(0xFFEF4444),
                        holderBg: _gpsOk
                            ? colors.softGreenFill
                            : colors.statTileStreakTint,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildStatusCard(
                        colors: colors,
                        isDark: isDark,
                        icon: Icons.directions_walk_rounded,
                        title: 'Step Sensor',
                        value: _sensorOk ? 'Ready' : 'No Permission',
                        accentColor: _sensorOk
                            ? colors.homeStatActiveTimeIcon
                            : colors.homeStatCaloriesIcon,
                        holderBg: _sensorOk
                            ? colors.softGreenFill
                            : colors.statTileStreakTint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // Activity selection grid
                Text(
                  'Choose Sport Category',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.4,
                  children: [
                    _buildActivityTile(
                      colors,
                      isDark,
                      accent,
                      ActivityType.outdoorWalk,
                      Icons.directions_walk_rounded,
                      'Outdoor Walk',
                    ),
                    _buildActivityTile(
                      colors,
                      isDark,
                      accent,
                      ActivityType.indoorWalk,
                      Icons.nordic_walking_rounded,
                      'Indoor Walk',
                    ),
                    _buildActivityTile(
                      colors,
                      isDark,
                      accent,
                      ActivityType.running,
                      Icons.directions_run_rounded,
                      'Running',
                    ),
                    _buildActivityTile(
                      colors,
                      isDark,
                      accent,
                      ActivityType.hiking,
                      Icons.terrain_rounded,
                      'Hiking',
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // Start button section
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _onStartPressed,
                        child: Container(
                          width: 132,
                          height: 132,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: colors.homeWeeklyBarHighlight,
                            border: Border.all(
                              color: colors.limeAccent.withValues(
                                alpha: isDark ? 0.65 : 0.45,
                              ),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.35),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.play_arrow_rounded,
                                  size: 48,
                                  color: colors.periodSelectedText,
                                ),
                                Text(
                                  'START',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w900,
                                    color: colors.periodSelectedText,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Pace target calibrated to steps',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontFamily: 'Inter',
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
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

  Future<void> _onStartPressed() async {
    final gpsService = ref.read(gpsServiceProvider);
    final permissionService = ref.read(permissionServiceProvider);

    final activityStatus = await Permission.activityRecognition.request();
    if (!mounted) return;
    if (activityStatus.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Step counting needs Activity Recognition permission. '
            'Please enable it in App Settings.',
          ),
          backgroundColor: Color(0xFFF59E0B),
          duration: Duration(seconds: 4),
        ),
      );
    }
    setState(() => _sensorOk = activityStatus.isGranted);

    var status = await permissionService.checkLocationPermission();
    if (status == LocationPermission.denied ||
        status == LocationPermission.unableToDetermine) {
      status = await permissionService.requestLocationPermission();
    }

    if (!mounted) return;
    if (status == LocationPermission.deniedForever) {
      final colors = context.appColors;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final accent = isDark ? colors.limeAccent : colors.primaryDarkGreenStart;

      final proceed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: colors.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.cardBorder),
          ),
          title: Row(
            children: [
              Icon(Icons.settings_suggest_rounded, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Settings Required',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Location permission has been permanently denied. '
            'Please open StepTracker App Settings and manually '
            'enable Location permission to track your walk.',
            style: TextStyle(
              color: colors.textSecondary,
              fontFamily: 'Inter',
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.periodSelectedBg,
                foregroundColor: colors.periodSelectedText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Open Settings',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

      if (proceed == true) await permissionService.openAppSettingsPage();
      return;
    }

    if (status == LocationPermission.whileInUse ||
        status == LocationPermission.always) {
      final bool serviceEnabled = await gpsService.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        final colors = context.appColors;
        final proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: colors.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: colors.cardBorder),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.location_off_rounded,
                  color: colors.homeStatCaloriesIcon,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'GPS is Disabled',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              'StepTracker requires GPS Location Services to track your '
              'walking route, calculate average pace, and save your '
              'distance accurately. Please enable Location Services.',
              style: TextStyle(
                color: colors.textSecondary,
                fontFamily: 'Inter',
                fontSize: 13,
                height: 1.4,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: colors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.periodSelectedBg,
                  foregroundColor: colors.periodSelectedText,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Open Settings',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );

        if (proceed == true) await gpsService.openLocationSettings();
        return;
      }

      setState(() => _gpsOk = true);

      final user = ref.read(currentUserProvider);
      if (user != null) {
        try {
          await ref.read(walkServiceProvider).startWalk(user.uid);
        } catch (e) {
          debugPrint('Error starting walk: $e');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to start walk: $e')),
          );
          return;
        }
      }
      if (!mounted) return;
      Navigator.of(context).pushNamed('/live-tracking');
    }
  }

  Widget _buildStatusCard({
    required AppColorsExtension colors,
    required bool isDark,
    required IconData icon,
    required String title,
    required String value,
    required Color accentColor,
    required Color holderBg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.cardBorder,
          width: colors.cardBorderWidth,
        ),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: holderBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accentColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontFamily: 'Inter',
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile(
    AppColorsExtension colors,
    bool isDark,
    Color accent,
    ActivityType type,
    IconData icon,
    String label,
  ) {
    final isSelected = _selectedType == type;

    return Material(
      color: isSelected ? colors.challengeDailyCardBg : colors.cardBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isSelected ? accent : colors.cardBorder,
          width: isSelected ? 2.0 : colors.cardBorderWidth,
        ),
      ),
      elevation: isDark ? 0 : 2,
      shadowColor: const Color(0x0C0B2A17),
      child: InkWell(
        onTap: () => setState(() => _selectedType = type),
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.softGreenFill
                    : (isDark
                        ? colors.softGreenFill.withValues(alpha: 0.4)
                        : const Color(0xFFF4F8EF)),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: isSelected ? accent : colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontFamily: 'Outfit',
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
