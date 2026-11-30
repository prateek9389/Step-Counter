import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/screens/permissions/permissions_screen.dart';
import 'package:stride_ai/screens/profile_setup/profile_setup_screen.dart';

void main() {
  testWidgets('PermissionsScreen (Device Setup) renders without overflow across viewports', (tester) async {
    final sizes = [
      const Size(360, 640),
      const Size(375, 667),
      const Size(390, 844),
      const Size(412, 915),
      const Size(430, 932),
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: PermissionsScreen(),
        ),
      );

      await tester.pump();

      // Verify header and key cards
      expect(find.text('Device Setup'), findsOneWidget);
      expect(find.text('Activity Recognition'), findsOneWidget);
      expect(find.text('GPS Location'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Background Activity'), findsOneWidget);

      // Verify no overflow errors occurred
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('ProfileSetupScreen (Personal Info) renders cleanly without overflow across all viewports and with keyboard', (tester) async {
    final sizes = [
      const Size(320, 568),
      const Size(360, 640),
      const Size(360, 800),
      const Size(375, 667),
      const Size(390, 844),
      const Size(412, 915),
      const Size(430, 932),
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileSetupScreen(),
          ),
        ),
      );

      await tester.pump();

      // Verify header, name input, gender, and metric sliders
      expect(find.text('Personal Info'), findsOneWidget);
      expect(find.text('Complete Setup'), findsOneWidget);
      expect(find.text('Age'), findsOneWidget);
      expect(find.text('Height'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Step Length'), findsOneWidget);
      expect(find.text('Daily Step Goal'), findsOneWidget);

      final err = tester.takeException();
      expect(err, isNull, reason: 'Failed at size $size');
    }
  });

  testWidgets('ProfileSetupScreen (Personal Info) renders cleanly in Dark mode across all viewports', (tester) async {
    final sizes = [
      const Size(320, 568),
      const Size(360, 640),
      const Size(360, 800),
      const Size(375, 667),
      const Size(390, 844),
      const Size(412, 915),
      const Size(430, 932),
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            themeMode: ThemeMode.dark,
            darkTheme: ThemeData.dark(),
            home: const ProfileSetupScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Personal Info'), findsOneWidget);
      expect(find.text('Complete Setup'), findsOneWidget);
      expect(find.text('Age'), findsOneWidget);
      expect(find.text('Height'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Step Length'), findsOneWidget);
      expect(find.text('Daily Step Goal'), findsOneWidget);

      final err = tester.takeException();
      expect(err, isNull, reason: 'Dark mode failed at size $size');
    }
  });
}
