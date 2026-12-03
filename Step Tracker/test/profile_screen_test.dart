import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/features/profile/data/profile_local_repository.dart';
import 'package:stride_ai/features/profile/domain/models/profile_models.dart';
import 'package:stride_ai/features/profile/presentation/controllers/profile_controller.dart';
import 'package:stride_ai/features/profile/presentation/profile_screen.dart';
import 'package:stride_ai/theme/app_theme.dart';

class _TestProfileRepo extends ProfileLocalRepository {
  UserProfileData _stored;
  _TestProfileRepo(this._stored) : super();

  @override
  UserProfileData getProfile() => _stored;

  @override
  Future<void> saveProfile(UserProfileData profile) async {
    _stored = profile;
  }
}

void main() {
  const viewports = [
    Size(320, 568), // iPhone SE 1st gen (extra small)
    Size(360, 800), // Standard Android
    Size(390, 844), // iPhone 14 / 15
    Size(412, 915), // Pixel 7 / 8
    Size(430, 932), // iPhone 14 / 15 Pro Max
  ];

  const sampleProfile = UserProfileData(
    name: 'Prateek Kumar',
    email: 'prateekkumar7120@gmail.com',
    level: 1,
    heightCm: 178.0,
    weightKg: 74.0,
    age: 26,
    gender: 'Male',
    dailyStepGoal: 10000,
  );

  List<Override> profileOverrides() => [
        profileLocalRepositoryProvider.overrideWithValue(
          _TestProfileRepo(sampleProfile),
        ),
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
            overrides: profileOverrides(),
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

        // Scroll to reveal menu cards & Logout button on smaller screens
        if (size.height <= 800) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
        }

        // List Cards & Logout
        expect(find.text('Weight History & BMI'), findsOneWidget);
        expect(find.text('Current BMI: 23.4 (Normal)'), findsOneWidget);
        expect(find.text('Weekly Health Reports'), findsOneWidget);
        expect(
          find.text('AI health summaries and fitness trends.'),
          findsOneWidget,
        );
        expect(find.text('Log Out'), findsOneWidget);

        // Bottom nav
        expect(find.text('Profile'), findsWidgets);
      });

      testWidgets(
          'Renders cleanly without overflow in Dark mode at ${size.width}x${size.height}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            overrides: profileOverrides(),
            child: MaterialApp(
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              home: const ProfileScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        expect(find.text('Your Profile'), findsOneWidget);
        expect(find.text('Prateek Kumar'), findsOneWidget);
        expect(find.text('prateekkumar7120@gmail.com'), findsOneWidget);
        expect(find.text('Level 1'), findsOneWidget);
        expect(find.text('178 cm'), findsOneWidget);
        expect(find.text('74.0 kg'), findsOneWidget);
        expect(find.text('26 y / Male'), findsOneWidget);
        expect(find.text('10,000'), findsOneWidget);

        if (size.height <= 800) {
          await tester.drag(
            find.byType(CustomScrollView),
            const Offset(0, -350),
          );
          await tester.pumpAndSettle();
        }

        expect(find.text('Weight History & BMI'), findsOneWidget);
        expect(find.text('Current BMI: 23.4 (Normal)'), findsOneWidget);
        expect(find.text('Weekly Health Reports'), findsOneWidget);
        expect(find.text('Log Out'), findsOneWidget);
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
          overrides: profileOverrides(),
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

      expect(find.text('Edit Diagnostics'), findsOneWidget);
      expect(find.text('Save Diagnostics'), findsOneWidget);

      final heightField = find.widgetWithText(TextFormField, '178');
      await tester.enterText(heightField, '180');

      final weightField = find.widgetWithText(TextFormField, '74.0');
      await tester.enterText(weightField, '80.0');

      await tester.tap(find.text('Save Diagnostics'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Diagnostics'), findsNothing);
      expect(find.text('180 cm'), findsOneWidget);
      expect(find.text('80.0 kg'), findsOneWidget);
      expect(find.text('Current BMI: 24.7 (Normal)'), findsOneWidget);
    });

    testWidgets('Tapping Settings button navigates to Settings screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: profileOverrides(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsWidgets);
    });

    testWidgets('Tapping Weight History & BMI navigates to WeightHistoryScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: profileOverrides(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            themeMode: ThemeMode.light,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Weight History & BMI'));
      await tester.pumpAndSettle();

      expect(find.text('Current Weight Log'), findsOneWidget);
      expect(find.text('BMI Calculator'), findsOneWidget);

      // Open BMI Calculator from Weight History & BMI
      await tester.tap(find.text('BMI Calculator'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('BMI Calculator'), findsOneWidget);
      expect(find.text('Calculated BMI'), findsOneWidget);
      expect(find.text('23.4'), findsOneWidget);

      // Switch to Imperial and back to Metric without overflow
      await tester.tap(find.text('Imperial (ft / lbs)'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Metric (cm / kg)'));
      await tester.pumpAndSettle();

      // Update numeric weight field and save back to profile
      final weightInput = find.widgetWithText(TextField, '74.0');
      await tester.enterText(weightInput, '80.0');
      await tester.pumpAndSettle();
      expect(find.text('25.2'), findsOneWidget);

      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(
        find.textContaining('Saved BMI 25.2'),
        findsOneWidget,
      );

      // Swipe slightly down to snap header back, go back, and verify updated WeightHistoryScreen
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, 140),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      expect(find.text('Weight History & BMI'), findsOneWidget);
      expect(find.text('25.2'), findsOneWidget);
      expect(find.textContaining('80.0 kg'), findsOneWidget);
    });
  });
}
