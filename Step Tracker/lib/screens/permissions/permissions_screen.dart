import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import '../../theme/step_tracker_theme.dart';
import '../../widgets/home/step_tracker_logo_icon.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> with WidgetsBindingObserver {
  // Configured with the exact colors of the Home Page KPI cards:
  // - Active Time: Green (#2ED573 / #ECFDF5 / #6EE7B7)
  // - Distance: Blue (#3B9BFF / #EFF6FF / #93C5FD)
  // - Calories: Orange (#FF8A3D / #FFEDD5 / #FDBA74)
  final Map<String, PermissionItem> _permissions = {
    'activity': PermissionItem(
      title: 'Activity Recognition',
      desc: 'Count your daily steps automatically using built-in phone hardware sensors.',
      icon: Icons.directions_walk_rounded,
      color: StepTrackerColors.activeTimeGreen,
      bgColor: StepTrackerColors.activeTimeGreenLight,
      waveColor: StepTrackerColors.activeTimeWave,
    ),
    'gps': PermissionItem(
      title: 'GPS Location',
      desc: 'Map outdoor walking paths and calculate accurate real-time distance and pace.',
      icon: Icons.location_on_rounded,
      color: StepTrackerColors.distanceBlue,
      bgColor: StepTrackerColors.distanceBlueLight,
      waveColor: StepTrackerColors.distanceWave,
    ),
    'notification': PermissionItem(
      title: 'Notifications',
      desc: 'Send daily step progress milestones, streak reminders, and calorie burn alerts.',
      icon: Icons.notifications_active_rounded,
      color: StepTrackerColors.caloriesOrange,
      bgColor: StepTrackerColors.caloriesPeach,
      waveColor: StepTrackerColors.caloriesWave,
    ),
    'background': PermissionItem(
      title: 'Background Activity',
      desc: 'Maintain count synchronization and track GPS trails even when phone is locked.',
      icon: Icons.sync_rounded,
      color: StepTrackerColors.activeTimeGreen,
      bgColor: StepTrackerColors.activeTimeGreenLight,
      waveColor: StepTrackerColors.activeTimeWave,
    ),
  };

  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkCurrentPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkCurrentPermissions();
    }
  }

  Future<void> _checkCurrentPermissions() async {
    for (var key in _permissions.keys) {
      bool isEnabled = false;
      if (key == 'gps') {
        final permission = await Geolocator.checkPermission();
        isEnabled = permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      } else {
        Permission? p;
        switch (key) {
          case 'activity':
            p = Permission.activityRecognition;
            break;
          case 'notification':
            p = Permission.notification;
            break;
          case 'background':
            p = Permission.locationAlways;
            break;
        }
        if (p != null) {
          isEnabled = (await p.status).isGranted;
        }
      }
      if (mounted) {
        setState(() {
          _permissions[key]!.isEnabled = isEnabled;
        });
      }
    }
  }

  Future<bool> _requestPermission(String key) async {
    if (key == 'gps') {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          await Geolocator.openLocationSettings();
          return false;
        }
      } catch (e) {
        debugPrint('GPS hardware check failed: $e');
      }

      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.deniedForever) {
          await openAppSettings();
          permission = await Geolocator.checkPermission();
        }

        return permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      } catch (e) {
        debugPrint('Geolocator permission request failed: $e');
        return false;
      }
    }

    Permission permission;
    switch (key) {
      case 'activity':
        permission = Permission.activityRecognition;
        break;
      case 'notification':
        permission = Permission.notification;
        break;
      case 'background':
        permission = Permission.locationAlways;
        break;
      default:
        return true;
    }

    try {
      final status = await permission.status;
      if (status.isGranted) return true;

      final result = await permission.request();
      if (result.isPermanentlyDenied) {
        await openAppSettings();
        return (await permission.status).isGranted;
      }
      return result.isGranted;
    } catch (e) {
      debugPrint('Permission request failed for $key: $e');
      return false;
    }
  }

  Future<void> _allowAll() async {
    setState(() {
      _isConnecting = true;
    });

    bool allGranted = true;
    for (var key in _permissions.keys) {
      if (!_permissions[key]!.isEnabled) {
        final granted = await _requestPermission(key);
        setState(() {
          _permissions[key]!.isEnabled = granted;
        });
        if (!granted && key == 'gps') {
          allGranted = false;
        }
      }
    }

    setState(() {
      _isConnecting = false;
    });

    if (allGranted && mounted) {
      Navigator.of(context).pushReplacementNamed('/profile-setup');
    }
  }

  bool get _allPermissionsGranted {
    return _permissions.values.every((item) => item.isEnabled);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : StepTrackerColors.backgroundLightTop,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? null : StepTrackerTheme.pageBackgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Top Brand Header ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const StepTrackerLogoIcon(
                            width: 32,
                            height: 32,
                            borderRadius: 8.5,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: RichText(
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Step',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Outfit',
                                      color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'Tracker',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Outfit',
                                      color: Color(0xFF0F766E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFD1FAE5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Step 1 of 2',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF0F766E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Title & Subtitle ─────────────────────────────────────
                Text(
                  'Device Setup',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w800,
                    fontSize: 26,
                    letterSpacing: -0.5,
                    color: isDark ? Colors.white : StepTrackerColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enable hardware permissions below for real-time step counts and GPS route tracking.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 12),

                // ── Permission Cards with Home KPI Corner Waves ─────────
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: _permissions.entries.map((entry) {
                        final key = entry.key;
                        final p = entry.value;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 5.0),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: p.isEnabled
                                  ? p.color.withValues(alpha: 0.6)
                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                              width: p.isEnabled ? 1.6 : 1.0,
                            ),
                            boxShadow: isDark
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : StepTrackerColors.softCardShadow,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Stack(
                              children: [
                                // Subtle organic corner wave matching Home KPI cards
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  width: 80,
                                  height: 52,
                                  child: CustomPaint(
                                    painter: _KpiCornerWavePainter(p.waveColor),
                                  ),
                                ),

                                // Card Content Row
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14.0,
                                    vertical: 12.0,
                                  ),
                                  child: Row(
                                    children: [
                                      // Icon Pill (KPI colored)
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF0F172A) : p.bgColor,
                                          borderRadius: BorderRadius.circular(13),
                                          border: Border.all(
                                            color: p.color.withValues(alpha: 0.25),
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Icon(p.icon, size: 22, color: p.color),
                                      ),
                                      const SizedBox(width: 12),

                                      // Text Description
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    p.title,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Outfit',
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 15,
                                                      color: isDark
                                                          ? Colors.white
                                                          : StepTrackerColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                if (p.isEnabled) ...[
                                                  const SizedBox(width: 6),
                                                  Icon(
                                                    Icons.check_circle_rounded,
                                                    size: 15,
                                                    color: p.color,
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              p.desc,
                                              style: TextStyle(
                                                fontSize: 12,
                                                height: 1.3,
                                                color: isDark
                                                    ? const Color(0xFF94A3B8)
                                                    : StepTrackerColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      // State Switch
                                      Switch(
                                        value: p.isEnabled,
                                        activeThumbColor: p.color,
                                        activeTrackColor: p.waveColor.withValues(alpha: 0.5),
                                        inactiveThumbColor: isDark
                                            ? const Color(0xFF64748B)
                                            : const Color(0xFFCBD5E1),
                                        inactiveTrackColor: isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFF1F5F9),
                                        onChanged: (val) async {
                                          if (val) {
                                            final granted = await _requestPermission(key);
                                            setState(() {
                                              p.isEnabled = granted;
                                            });
                                          } else {
                                            setState(() {
                                              p.isEnabled = false;
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Action Button (Teal-to-Cyan Home Gradient) ───────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isConnecting ? null : _allowAll,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00C9A7),
                            Color(0xFF0EA5E9),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: StepTrackerColors.buttonGlowShadow,
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: _isConnecting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                _allPermissionsGranted
                                    ? 'Continue to Profile Setup'
                                    : 'Grant All Permissions',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Outfit',
                                  letterSpacing: 0.3,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),

                if (!_allPermissionsGranted) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/profile-setup');
                      },
                      child: Text(
                        'Skip for now',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF94A3B8) : StepTrackerColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PermissionItem {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final Color waveColor;
  bool isEnabled;

  PermissionItem({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.waveColor,
    this.isEnabled = false,
  });
}

/// Decorative organic wave matching the Home Screen KPI corner waves
class _KpiCornerWavePainter extends CustomPainter {
  final Color waveColor;

  const _KpiCornerWavePainter(this.waveColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..shader = LinearGradient(
        colors: [
          waveColor.withValues(alpha: 0.35),
          waveColor.withValues(alpha: 0.08),
        ],
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path1 = Path()
      ..moveTo(size.width * 0.1, size.height)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.3,
        size.width,
        size.height * 0.15,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path1, paint1);

    final paint2 = Paint()
      ..shader = LinearGradient(
        colors: [
          waveColor.withValues(alpha: 0.22),
          waveColor.withValues(alpha: 0.04),
        ],
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path2 = Path()
      ..moveTo(size.width * 0.3, size.height)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.55,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant _KpiCornerWavePainter oldDelegate) =>
      oldDelegate.waveColor != waveColor;
}
