import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stride_ai/core/theme/app_colors_extension.dart';
import 'package:stride_ai/features/profile/presentation/profile_screen.dart';
import 'package:stride_ai/screens/auth/login_screen.dart';
import 'package:stride_ai/screens/auth/signup_screen.dart';
import 'package:stride_ai/theme/app_theme.dart';

void main() {
  group('Auth Dark Mode Brand Visibility', () {
    testWidgets('SignupScreen StepTracker brand uses light/lime colors in Dark mode',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const SignupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final richTexts = tester.widgetList<RichText>(find.byType(RichText));
      final brandRich = richTexts.firstWhere((rt) {
        final span = rt.text;
        return span is TextSpan &&
            (span.children?.any(
                  (c) => c is TextSpan && c.text == 'Step',
                ) ??
                false);
      });

      final rootSpan = brandRich.text as TextSpan;
      final stepSpan = rootSpan.children![0] as TextSpan;
      final trackerSpan = rootSpan.children![1] as TextSpan;

      expect(stepSpan.style?.color, equals(AppColorsExtension.dark.textPrimary));
      expect(
        trackerSpan.style?.color,
        equals(AppColorsExtension.dark.limeAccent),
      );
    });

    testWidgets('LoginScreen StepTracker brand uses light/lime colors in Dark mode',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final richTexts = tester.widgetList<RichText>(find.byType(RichText));
      final brandRich = richTexts.firstWhere((rt) {
        final span = rt.text;
        return span is TextSpan &&
            (span.children?.any(
                  (c) => c is TextSpan && c.text == 'Step',
                ) ??
                false);
      });

      final rootSpan = brandRich.text as TextSpan;
      final stepSpan = rootSpan.children![0] as TextSpan;
      final trackerSpan = rootSpan.children![1] as TextSpan;

      expect(stepSpan.style?.color, equals(AppColorsExtension.dark.textPrimary));
      expect(
        trackerSpan.style?.color,
        equals(AppColorsExtension.dark.limeAccent),
      );
    });
  });

  group('Profile Logout Button', () {
    testWidgets('ProfileScreen displays Log Out button and opens confirmation dialog',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Log Out'),
        200,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Log Out'), findsOneWidget);
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();

      expect(
        find.text('Are you sure you want to log out of Step Tracker?'),
        findsOneWidget,
      );
    });
  });
}
