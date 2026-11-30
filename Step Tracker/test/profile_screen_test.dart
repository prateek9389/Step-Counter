import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stride_ai/theme/app_theme.dart';
import 'package:stride_ai/features/profile/presentation/profile_screen.dart';
import 'package:stride_ai/features/profile/presentation/controllers/profile_controller.dart';

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen (extra small)
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone 14 / 15 Pro Max
  ];

  group('ProfileScreen Multi-Viewport & Layout Tests', () {
    for (final size in viewports) {
      testWidgets(
          'Renders cleanly without overflow in Light mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              themeMode: ThemeMode.light,
              home: const ProfileScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Header verification
        expect(find.text('Your Profile'), findsOneWidget);

        // Profile Hero Card verification
        expect(find.text('Prateek Kumar'), findsOneWidget);
        expect(find.text('prateekkumar7120@gmail.com'), findsOneWidget);
        expect(find.text('Level 1'), findsOneWidget);

        // Physical Diagnostics Heading
        expect(find.text('Physical Diagnostics'), findsOneWidget);
        expect(find.text('Edit'), findsOneWidget);

        // Diagnostic Tiles
        expect(find.text('Height'), findsOneWidget);
        expect(find.text('178 cm'), findsOneWidget);
        expect(find.text('Weight'), findsOneWidget);
        expect(find.text('74.0 kg'), findsOneWidget);
        expect(find.text('Age / Gender'), findsOneWidget);
        expect(find.text('26 y / Male'), findsOneWidget);
        expect(find.text('Goal (Steps)'), findsOneWidget);
        expect(find.text('10,000'), findsOneWidget);

        // On compact screens, scroll down to reveal menu cards
        if (size.height <= 600) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
        }

        // List Cards
        expect(find.text('Weight History & BMI'), findsOneWidget);
        expect(find.text('Current BMI: 23.4 (Normal)'), findsOneWidget);
        expect(find.text('Weekly Health Reports'), findsOneWidget);
        expect(
          find.text('AI health summaries and fitness trends.'),
          findsOneWidget,
        );

        // Bottom nav
        expect(find.text('Profile'), findsWidgets); // label + bottom nav
      });

      testWidgets(
          'Renders cleanly without overflow in Dark mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const ProfileScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        // Header verification
        expect(find.text('Your Profile'), findsOneWidget);

        // Profile Hero Card verification
        expect(find.text('Prateek Kumar'), findsOneWidget);
        expect(find.text('prateekkumar7120@gmail.com'), findsOneWidget);
        expect(find.text('Level 1'), findsOneWidget);

        // Diagnostic tiles
        expect(find.text('Physical Diagnostics'), findsOneWidget);
        expect(find.text('178 cm'), findsOneWidget);
        expect(find.text('74.0 kg'), findsOneWidget);
        expect(find.text('26 y / Male'), findsOneWidget);
        expect(find.text('10,000'), findsOneWidget);

        if (size.height <= 600) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
        }

        expect(find.text('Weight History & BMI'), findsOneWidget);
        expect(find.text('Current BMI: 23.4 (Normal)'), findsOneWidget);
        expect(find.text('Weekly Health Reports'), findsOneWidget);
      });
    }
  });

  group('ProfileScreen Interactivity & Editing Tests', () {
    testWidgets('Tapping Edit opens sheet and updates diagnostics & BMI',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initial diagnostics
      expect(find.text('178 cm'), findsOneWidget);
      expect(find.text('74.0 kg'), findsOneWidget);
      expect(find.text('Current BMI: 23.4 (Normal)'), findsOneWidget);

      // Tap Edit button
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      // Modal bottom sheet should be open
      expect(find.text('Edit Diagnostics'), findsOneWidget);
      expect(find.text('Save Diagnostics'), findsOneWidget);

      // Change Weight to 80.0 and Height to 180
      final heightField = find.widgetWithText(TextFormField, '178');
      await tester.enterText(heightField, '180');

      final weightField = find.widgetWithText(TextFormField, '74.0');
      await tester.enterText(weightField, '80.0');

      // Tap Save
      await tester.tap(find.text('Save Diagnostics'));
      await tester.pumpAndSettle();

      // Bottom sheet closed
      expect(find.text('Edit Diagnostics'), findsNothing);

      // Diagnostic tiles should now be updated
      expect(find.text('180 cm'), findsOneWidget);
      expect(find.text('80.0 kg'), findsOneWidget);

      // BMI recalculated: 80 / (1.80 * 1.80) = 24.7 (Normal)
      expect(find.text('Current BMI: 24.7 (Normal)'), findsOneWidget);
    });

    testWidgets('Tapping Settings button navigates to Settings screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap settings button
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();

      // Settings screen should be visible
      expect(find.text('Settings'), findsWidgets);
    });

    testWidgets('Tapping Weight History & BMI navigates to WeightHistoryScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap Weight History card
      await tester.tap(find.text('Weight History & BMI'));
      await tester.pumpAndSettle();

      // Weight History screen should be opened
      expect(find.text('Weight Trend (Past 6 Months)'), findsOneWidget);
    });
  });
}
