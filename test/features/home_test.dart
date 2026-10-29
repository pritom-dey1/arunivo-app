import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arunivo_app/app/main_shell.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/dashboard/presentation/screens/patient_dashboard_screen.dart';
import 'package:arunivo_app/features/blood_requests/presentation/screens/blood_support_placeholder_screen.dart';
import 'package:arunivo_app/features/doctors/presentation/screens/doctor_listing_screen.dart';

void main() {
  Widget buildTestApp({double textScale = 1.0, int initialIndex = 0}) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(textScale),
          size: const Size(400, 900),
        ),
        child: MainShell(initialIndex: initialIndex),
      ),
    );
  }

  group('Arunivo Home Screen & Navigation Tests', () {
    testWidgets('1. Exactly four bottom-navigation destinations in order', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Verify bottom navigation destinations
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Doctors'), findsOneWidget);
      expect(find.text('Blood'), findsOneWidget);
      expect(find.text('Community'), findsOneWidget);

      // Verify Appointments and Profile are NOT in bottom navigation
      expect(
        find.widgetWithText(BottomNavigationBar, 'Appointments'),
        findsNothing,
      );
      expect(find.widgetWithText(BottomNavigationBar, 'Profile'), findsNothing);
    });

    testWidgets(
      '2. Profile avatar opens Patient Dashboard with back navigation',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Find profile avatar via key
        final avatarFinder = find.byKey(const Key('home_profile_avatar'));
        expect(avatarFinder, findsOneWidget);

        // Tap avatar to open Dashboard
        await tester.tap(avatarFinder);
        await tester.pumpAndSettle();

        // Verify Patient Dashboard screen is presented
        expect(find.byType(PatientDashboardScreen), findsOneWidget);
        expect(find.text('Patient Dashboard'), findsOneWidget);
        expect(find.text('My Appointments'), findsOneWidget);
        expect(find.text('My Prescriptions'), findsOneWidget);
        expect(find.text('Donor Profile & Status'), findsOneWidget);
        expect(find.text('Settings & Privacy'), findsOneWidget);

        // Tap back button
        final backButton = find.byTooltip('Back to Home');
        expect(backButton, findsOneWidget);
        await tester.tap(backButton);
        await tester.pumpAndSettle();

        // Verify returned back to Home
        expect(find.byType(PatientDashboardScreen), findsNothing);
        expect(find.text('Care starts with a connection.'), findsOneWidget);
      },
    );

    testWidgets(
      '3. Home hero actions navigate to Doctors and Blood destinations',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Find Primary CTA: "Find a doctor"
        final findDoctorBtn = find.text('Find a doctor');
        expect(findDoctorBtn, findsOneWidget);

        await tester.tap(findDoctorBtn);
        await tester.pumpAndSettle();

        // Verify switched to Doctors destination
        expect(find.byType(DoctorListingScreen), findsOneWidget);

        // Switch back to Home tab (index 0)
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();

        // Find Secondary CTA: "Blood support"
        final bloodSupportBtn = find.text('Blood support');
        expect(bloodSupportBtn, findsOneWidget);

        await tester.tap(bloodSupportBtn);
        await tester.pumpAndSettle();

        // Verify switched to Blood Support tab
        expect(find.byType(BloodSupportScreen), findsOneWidget);
      },
    );

    testWidgets('4. Specialty shortcut navigates to filtered doctor listing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap General Medicine shortcut tile
      final generalMedicineTile = find.byKey(
        const Key('specialty_General Medicine'),
      );
      expect(generalMedicineTile, findsOneWidget);

      await tester.tap(generalMedicineTile);
      await tester.pumpAndSettle();

      // Verify DoctorListingScreen opened with active filter and General Medicine specialist
      expect(find.byType(DoctorListingScreen), findsOneWidget);
      expect(find.text('Dr. Rafiqul Islam'), findsOneWidget);
    });

    testWidgets('5. Community tab displays editorial health content feed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap Community bottom nav item
      await tester.tap(find.text('Community'));
      await tester.pumpAndSettle();

      // Verify Community Feed content
      expect(find.text('ARUNIVO COMMUNITY'), findsOneWidget);
      expect(
        find.text('Health knowledge, thoughtfully shared.'),
        findsOneWidget,
      );
      expect(find.text('Search articles or health topics'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Everyday wellness'), findsOneWidget);
      expect(
        find.text(
          'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
        ),
        findsOneWidget,
      );
    });

    testWidgets('6. Home screen displays community health posts section', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Scroll to community section on Home screen
      final communitySectionFinder = find.text('Community Health Insights');
      await tester.scrollUntilVisible(
        communitySectionFinder,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Verify the 2 health posts are visible
      expect(communitySectionFinder, findsOneWidget);
      expect(
        find.text(
          'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Essential Pre-Donation Guidelines for Voluntary Blood Donors',
        ),
        findsOneWidget,
      );

      // Tap the first post to verify post detail preview modal opens
      await tester.tap(
        find.text(
          'Managing Blood Pressure: Everyday Habits That Help in Changing Weather',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Full community discussions, comments, and post creation are coming soon.',
        ),
        findsOneWidget,
      );

      // Close the modal
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets(
      '7. Home screen renders gracefully under 1.5x text scale without errors',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestApp(textScale: 1.5));
        await tester.pumpAndSettle();

        // Verify top hero is visible without layout exceptions
        expect(find.text('Care starts with a connection.'), findsOneWidget);
        expect(find.text('Find a doctor'), findsOneWidget);

        // Scroll until Voluntary Blood Support is visible to verify responsive layout
        final bloodFinder = find.text('Voluntary Blood Support');
        await tester.scrollUntilVisible(
          bloodFinder,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(bloodFinder, findsOneWidget);
      },
    );
  });
}
