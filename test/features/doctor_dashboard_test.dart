import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/dashboard/presentation/screens/doctor_dashboard_screen.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/patient_dashboard_header.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/dashboard_bottom_nav_bar.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/doctor_practice_analytics_card.dart';

void main() {
  group('Doctor Dashboard Layout & 3-Tab Bottom Navigation Tests', () {
    testWidgets('1. DoctorDashboard renders header with doctor name and 3 bottom destinations', (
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

      // Verify Header matches Patient Dashboard header layout
      expect(find.byType(PatientDashboardHeader), findsOneWidget);
      expect(find.text('Good Morning,'), findsOneWidget);
      expect(find.text('Doctor Dashboard'), findsOneWidget);
      expect(find.byKey(const Key('doctor_dashboard_back_button')), findsOneWidget);

      // Verify Bottom Nav Bar with 3 tabs
      expect(find.byType(DashboardBottomNavBar), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Appointment'), findsOneWidget);
      expect(find.text('Setting'), findsOneWidget);
      // Verify Blood tab is NOT present in Doctor Dashboard
      expect(find.text('Blood'), findsNothing);

      // Verify Tab 0 content: Practice Analytics & Graph Card
      expect(find.byType(DoctorPracticeAnalyticsCard), findsOneWidget);
      expect(find.text('Weekly Patient Flow'), findsOneWidget);
      expect(find.text('Total Patients'), findsOneWidget);
      expect(find.text('Care Satisfaction'), findsOneWidget);
      expect(find.text('Consultation Modes'), findsOneWidget);

      // Verify metric chip switcher
      await tester.tap(find.text('Hours'));
      await tester.pumpAndSettle();
      expect(find.text('Clinical Practice Hours'), findsOneWidget);

      // Verify removed sections are NOT in Tab 0
      expect(find.text('Clinical Practice Tools'), findsNothing);
      expect(find.text('BMDC Verification In Review'), findsNothing);
    });

    testWidgets('2. Tab switching navigates to Appointment and Setting tabs smoothly', (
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

      // Tap Appointment tab
      await tester.tap(find.text('Appointment'));
      await tester.pumpAndSettle();

      expect(find.text("Today's Patient Consultations"), findsOneWidget);
      expect(find.text('Nasreen Akter'), findsOneWidget);
      expect(find.text('Rafiqul Islam'), findsOneWidget);

      // Tap Setting tab
      await tester.tap(find.text('Setting'));
      await tester.pumpAndSettle();

      expect(find.text('Clinical Practice'), findsOneWidget);
      expect(find.text('Visiting Hours'), findsOneWidget);
      expect(find.text('Notifications & Alerts'), findsOneWidget);
      expect(find.byKey(const Key('doctor_dashboard_logout_button')), findsOneWidget);

      // Tap Dashboard tab to return to Overview
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();

      expect(find.text('Weekly Patient Flow'), findsOneWidget);
    });
  });
}

