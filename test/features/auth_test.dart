import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/auth/presentation/screens/auth_screen.dart';
import 'package:arunivo_app/features/auth/presentation/widgets/auth_tab_selector.dart';
import 'package:arunivo_app/app/widgets/arunivo_bottom_nav_bar.dart';
import 'package:arunivo_app/features/dashboard/presentation/screens/doctor_dashboard_screen.dart';
import 'package:arunivo_app/features/community/presentation/widgets/create_community_post_sheet.dart';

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

    testWidgets('5. Forgot password sheet opens with email-only recovery OTP input', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.byKey(const Key('forgot_password_email_field')), findsOneWidget);
      expect(find.text('Send Recovery OTP'), findsOneWidget);

      // Submitting invalid email shows inline validation error
      await tester.tap(find.text('Send Recovery OTP'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a valid email address.'), findsOneWidget);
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

    testWidgets('9. Doctor role registration lands on Home screen and avatar opens Doctor Dashboard', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestWidget(initialTab: AuthTab.signUp));
      await tester.pumpAndSettle();

      // Select Doctor role
      await tester.tap(find.byKey(const Key('role_choice_doctor')));
      await tester.pumpAndSettle();

      final signUpButton = find.byKey(const Key('auth_sign_up_submit_button'));
      await tester.ensureVisible(signUpButton);
      await tester.tap(signUpButton);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // Verify lands on Doctor Home screen with doctor name and Facebook-style community feed
      expect(find.byKey(const Key('doctor_home_hero_name')), findsOneWidget);
      expect(find.text('Community Health Feed'), findsOneWidget);
      expect(find.byKey(const Key('doctor_create_post_trigger_button')), findsOneWidget);

      // Verify no patient-facing doctor appointment booking widgets exist
      expect(find.text('Top Verified Doctors'), findsNothing);
      expect(find.text('Specialties'), findsNothing);

      // Verify NO bottom navigation bar exists for doctor (single page view)
      expect(find.byType(ArunivoBottomNavBar), findsNothing);

      // Verify NO blood view or blood option exists in doctor view
      expect(find.text('Emergency Blood Network'), findsNothing);
      expect(find.text('Blood Support'), findsNothing);

      // Verify Doctor Hero section has Enter Online Chamber action
      expect(find.byKey(const Key('doctor_hero_chamber_button')), findsOneWidget);
      expect(find.text('Enter Online Chamber'), findsOneWidget);

      // Test Facebook-style community post creation modal with file attachment
      await tester.tap(find.byKey(const Key('doctor_create_post_trigger_button')));
      await tester.pumpAndSettle();

      expect(find.text('Create Community Post'), findsOneWidget);
      expect(find.byKey(const Key('create_post_title_input')), findsOneWidget);
      expect(find.byKey(const Key('create_post_content_input')), findsOneWidget);
      expect(find.byKey(const Key('create_post_select_image_button')), findsOneWidget);

      // Select local image file
      const transparentPngBase64 =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
      CreateCommunityPostSheet.testImageBytes = base64Decode(transparentPngBase64);
      CreateCommunityPostSheet.testImageName = 'clinical_case_photo.png';
      addTearDown(() {
        CreateCommunityPostSheet.testImageBytes = null;
        CreateCommunityPostSheet.testImageName = null;
      });

      await tester.ensureVisible(find.byKey(const Key('create_post_select_image_button')));
      await tester.tap(find.byKey(const Key('create_post_select_image_button')));
      await tester.pumpAndSettle();

      expect(find.text('clinical_case_photo.png'), findsOneWidget);

      // Enter title and content and publish
      await tester.enterText(
        find.byKey(const Key('create_post_title_input')),
        'Seasonal Dengue Prevention Tips',
      );
      await tester.enterText(
        find.byKey(const Key('create_post_content_input')),
        'Eliminate stagnant water around homes and use mosquito repellents regularly.',
      );
      await tester.tap(find.byKey(const Key('create_post_publish_button')));
      await tester.pumpAndSettle();

      // Verify post modal closes and post appears in the feed
      expect(find.text('Create Community Post'), findsNothing);
      expect(find.text('Seasonal Dengue Prevention Tips'), findsOneWidget);

      // Tap profile avatar in top header
      final avatarBtn = find.byKey(const Key('home_profile_avatar'));
      expect(avatarBtn, findsOneWidget);
      await tester.tap(avatarBtn);
      await tester.pumpAndSettle();

      // Verify DoctorDashboardScreen is opened
      expect(find.byType(DoctorDashboardScreen), findsOneWidget);
      expect(find.text('Doctor Dashboard'), findsOneWidget);

      // Verify return to Doctor Home works via back button
      final backBtn = find.byKey(const Key('doctor_dashboard_back_button'));
      await tester.tap(backBtn);
      await tester.pumpAndSettle();

      expect(find.byType(DoctorDashboardScreen), findsNothing);
      expect(find.byKey(const Key('doctor_home_hero_name')), findsOneWidget);
    });

    testWidgets('10. Doctor Dashboard logout button confirms and returns to AuthScreen', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify doctor dashboard renders
      expect(find.text('Doctor Dashboard'), findsOneWidget);

      // Navigate to Setting tab
      await tester.tap(find.text('Setting'));
      await tester.pumpAndSettle();

      // Tap logout button in Setting tab
      final logoutBtn = find.byKey(const Key('doctor_dashboard_logout_button'));
      await tester.ensureVisible(logoutBtn);
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      // Verify logout dialog
      expect(find.text('Confirm Logout'), findsOneWidget);
      expect(
        find.text('Are you sure you want to log out of your Arunivo doctor session?'),
        findsOneWidget,
      );

      // Confirm logout in dialog
      final dialogLogoutBtn = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Log out'),
      );
      await tester.tap(dialogLogoutBtn);
      await tester.pumpAndSettle();

      // Verify returned to AuthScreen
      expect(find.byType(DoctorDashboardScreen), findsNothing);
      expect(find.byType(AuthScreen), findsOneWidget);
    });
  });
}
