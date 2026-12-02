import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/models/walk_session.dart';
import 'package:stride_ai/screens/dashboard/walk_tab.dart';
import 'package:stride_ai/screens/walk/walk_summary_screen.dart';
import 'package:stride_ai/theme/app_theme.dart';

void main() {
  const viewports = [
    Size(320, 568),
    Size(412, 915),
  ];

  final sampleActivity = WalkSession(
    id: 'walk-test-1',
    uid: 'user-1',
    trackingStatus: TrackingStatus.completed,
    startTime: DateTime(2026, 12, 2, 8, 30),
    endTime: DateTime(2026, 12, 2, 8, 50),
    steps: 2450,
    distanceKm: 1.85,
    calories: 140,
    durationSeconds: 1200,
    avgSpeedKmH: 5.5,
    maxSpeedKmH: 6.2,
    currentSpeedKmH: 0.0,
    currentPaceString: '09:30',
    route: const [
      GeoPoint(28.6139, 77.2090),
      GeoPoint(28.6149, 77.2100),
    ],
  );

  group('WalkTab Light & Dark Theme Tests', () {
    for (final isDark in [false, true]) {
      for (final size in viewports) {
        testWidgets(
          'WalkTab renders cleanly in ${isDark ? "Dark" : "Light"} mode at ${size.width}x${size.height}',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            late AppColorsExtension capturedColors;

            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp(
                  theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                  home: Builder(
                    builder: (context) {
                      capturedColors = context.appColors;
                      return const Scaffold(body: WalkTab());
                    },
                  ),
                ),
              ),
            );

            await tester.pump(const Duration(milliseconds: 500));

            expect(tester.takeException(), isNull);
            expect(
              capturedColors.background,
              equals(
                isDark
                    ? AppColorsExtension.dark.background
                    : AppColorsExtension.light.background,
              ),
            );
            expect(find.text('START'), findsOneWidget);
          },
        );
      }
    }
  });

  group('WalkSummaryScreen Light & Dark Theme Tests', () {
    for (final isDark in [false, true]) {
      for (final size in viewports) {
        testWidgets(
          'WalkSummaryScreen renders cleanly in ${isDark ? "Dark" : "Light"} mode at ${size.width}x${size.height}',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            late AppColorsExtension capturedColors;

            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp(
                  theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
                  home: Builder(
                    builder: (context) {
                      capturedColors = context.appColors;
                      return WalkSummaryScreen(activity: sampleActivity);
                    },
                  ),
                ),
              ),
            );

            // Finite pump because WalkSummaryScreen embeds LiveMapCard with a repeating pulse animation.
            await tester.pump(const Duration(milliseconds: 800));

            expect(tester.takeException(), isNull);
            expect(
              capturedColors.background,
              equals(
                isDark
                    ? AppColorsExtension.dark.background
                    : AppColorsExtension.light.background,
              ),
            );
            expect(find.text('1.85 km'), findsOneWidget);
            expect(find.text('Save & Finish'), findsOneWidget);
          },
        );
      }
    }
  });
}
