import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/auth/presentation/screens/auth_screen.dart';
import 'package:arunivo_app/features/auth/presentation/widgets/auth_tab_selector.dart';

void main() {
  Widget buildTestWidget({AuthTab initialTab = AuthTab.signIn}) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: AuthScreen(initialTab: initialTab),
    );
  }

  group('Arunivo Authentication & Onboarding UI Tests', () {
    testWidgets('1. AuthScreen renders header, branding, and default Sign In tab', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Centered branding logo & greeting
      expect(find.byKey(const Key('auth_centered_logo')), findsOneWidget);
      expect(find.text('Arunivo'), findsNothing);
      expect(find.text('Healthcare Connected'), findsNothing);
      expect(find.text('Welcome back'), findsOneWidget);

      // Tab switcher
      expect(find.byKey(const Key('auth_tab_sign_in')), findsOneWidget);
      expect(find.byKey(const Key('auth_tab_sign_up')), findsOneWidget);

      // Sign In Form elements (Email-only login)
      expect(find.text('Email Address'), findsWidgets);
      expect(find.text('Phone Number or Email'), findsNothing);
      expect(find.text('Password'), findsWidgets);
      expect(find.text('Remember me'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.byKey(const Key('auth_sign_in_submit_button')), findsOneWidget);
      expect(find.text('Continue with Google'), findsNothing);
    });

    testWidgets('2. Tab switching smoothly transitions between Sign In and Sign Up with 2 roles', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap on Create Account tab
      await tester.tap(find.byKey(const Key('auth_tab_sign_up')));
      await tester.pumpAndSettle();

      // Verify Sign Up view is now visible with only Patient & Doctor roles
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.text('I am joining as:'), findsOneWidget);
      expect(find.byKey(const Key('role_choice_patient')), findsOneWidget);
      expect(find.byKey(const Key('role_choice_doctor')), findsOneWidget);
      expect(find.byKey(const Key('role_choice_donor')), findsNothing);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Mobile Number (Bangladesh)'), findsOneWidget);
      expect(find.text('+880'), findsOneWidget);
      expect(find.byKey(const Key('auth_sign_up_submit_button')), findsOneWidget);

      // Switch back to Sign In via top tab switcher
      await tester.tap(find.byKey(const Key('auth_tab_sign_in')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('3. Role selection toggles between Patient and Doctor without BMDC note', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(initialTab: AuthTab.signUp));
      await tester.pumpAndSettle();

      // Select Doctor role
      await tester.tap(find.byKey(const Key('role_choice_doctor')));
      await tester.pumpAndSettle();

      expect(find.text('Dr. First Last'), findsOneWidget);
      expect(
        find.textContaining('BMDC registration'),
        findsNothing,
      );

      // Select Patient role
      await tester.tap(find.byKey(const Key('role_choice_patient')));
      await tester.pumpAndSettle();

      expect(find.text('e.g. Tanvir Ahmed'), findsOneWidget);
    });

    testWidgets('4. Terms of Service dialog can be opened', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget(initialTab: AuthTab.signUp));
      await tester.pumpAndSettle();

      final termsLink = find.text('Terms of Service');
      await tester.ensureVisible(termsLink);
      await tester.tap(termsLink);
      await tester.pumpAndSettle();

      expect(find.text('Terms & Healthcare Disclaimers'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    });

    testWidgets('5. Forgot password sheet opens and simulates link dispatch', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('Send Recovery Link'), findsOneWidget);

      // Type email and submit
      await tester.enterText(
        find.widgetWithText(TextFormField, '').first,
        'patient@arunivo.com',
      );
      await tester.tap(find.text('Send Recovery Link'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('Recovery Link Sent!'), findsOneWidget);
    });

    testWidgets('6. Password visibility toggle works correctly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final toggleButton = find.byKey(const Key('sign_in_password_toggle'));
      await tester.ensureVisible(toggleButton);
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('7. Sign In submission transitions to Home screen', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final signInButton = find.byKey(const Key('auth_sign_in_submit_button'));
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Care starts with a connection.'), findsOneWidget);
    });

    testWidgets('8. Sign Up submission transitions to Home screen', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget(initialTab: AuthTab.signUp));
      await tester.pumpAndSettle();

      final signUpButton = find.byKey(const Key('auth_sign_up_submit_button'));
      await tester.ensureVisible(signUpButton);
      await tester.tap(signUpButton);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Care starts with a connection.'), findsOneWidget);
    });
  });
}
