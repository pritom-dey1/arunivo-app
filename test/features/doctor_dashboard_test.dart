import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/appointments/data/appointments_state_controller.dart';
import 'package:arunivo_app/features/dashboard/presentation/screens/doctor_dashboard_screen.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/patient_dashboard_header.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/dashboard_bottom_nav_bar.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/doctor_practice_analytics_card.dart';
import 'package:arunivo_app/features/doctor_verification/presentation/widgets/doctor_verification_sheet.dart';
import 'package:arunivo_app/features/notifications/data/models/app_notification_model.dart';
import 'package:arunivo_app/features/notifications/data/push_notification_controller.dart';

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

    testWidgets('3. Appointment Tab: Upcoming appointments, Join session, Prescribe Rx, and Patient profile', (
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

      // Open Appointment Tab
      await tester.tap(find.text('Appointment'));
      await tester.pumpAndSettle();

      // Verify sub-tabs: Upcoming, Pending, History
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);

      // Verify Upcoming appointments
      expect(find.text('Nasreen Akter'), findsOneWidget);
      expect(find.text('Waiting in Chamber'), findsOneWidget);

      // Test Join Session / Call Chamber
      await tester.tap(find.text('Call Chamber').first);
      await tester.pumpAndSettle();
      expect(find.text('Call into Chamber'), findsOneWidget);
      expect(find.text('Mark In Consultation'), findsOneWidget);
      await tester.tap(find.text('Mark In Consultation'));
      await tester.pumpAndSettle();

      // Open Patient Profile sheet by tapping on the patient card
      await tester.tap(find.text('Nasreen Akter'));
      await tester.pumpAndSettle();
      expect(find.text('Clinical Baseline & Vitals'), findsOneWidget);
      expect(find.text('Chief Complaint & Appointment Reason'), findsOneWidget);
      expect(find.text('Clinical History & Past Consultations'), findsOneWidget);

      // Close sheet by tapping outside or dragging, or tap Prescribe Rx from inside profile
      await tester.tap(find.text('Prescribe Rx'));
      await tester.pumpAndSettle();

      // Verify Prescription Sheet
      expect(find.text('Digital Prescription (Rx)'), findsOneWidget);
      expect(find.text('Clinical Diagnosis / Impression'), findsOneWidget);
      expect(find.text('Tab. Telmisartan 40mg'), findsOneWidget);
      expect(find.text('Add Drug'), findsOneWidget);

      // Add a drug
      await tester.tap(find.text('Add Drug'));
      await tester.pumpAndSettle();
      expect(find.text('Tab. Paracetamol 500mg'), findsOneWidget);

      // Verify Preview Prescription and Send Prescription CTAs
      expect(find.text('Preview Prescription'), findsOneWidget);
      expect(find.text('Send Prescription'), findsOneWidget);

      // Issue prescription
      await tester.tap(find.text('Send Prescription'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Prescription issued & instantly dispatched'), findsOneWidget);
    });

    testWidgets('4. Appointment Tab: Pending requests review and one-tap approval workflow', (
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

      // Open Appointment Tab
      await tester.tap(find.text('Appointment'));
      await tester.pumpAndSettle();

      // Switch to Pending Requests tab
      await tester.tap(find.text('Pending'));
      await tester.pumpAndSettle();

      // Verify pending patients
      expect(find.text('Anisur Rahman'), findsOneWidget);
      expect(find.text('Approval Needed'), findsWidgets);
      expect(find.text('Approve Patient'), findsWidgets);

      // Tap Approve Patient for Anisur Rahman
      await tester.tap(find.text('Approve Patient').first);
      await tester.pumpAndSettle();

      // Verify snackbar
      expect(find.textContaining('Appointment approved for Anisur Rahman'), findsOneWidget);

      // Anisur Rahman is now removed from Pending
      expect(find.text('Anisur Rahman'), findsNothing);

      // Switch back to Upcoming tab to verify Anisur Rahman is in Upcoming
      await tester.tap(find.text('Upcoming'));
      await tester.pumpAndSettle();
      expect(find.text('Anisur Rahman'), findsOneWidget);
    });

    testWidgets('5. Appointment Tab: Patient History shows past consultations and diagnosis', (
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

      // Open Appointment Tab
      await tester.tap(find.text('Appointment'));
      await tester.pumpAndSettle();

      // Switch to History sub-tab
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      // Verify past records
      expect(find.text('Fahim Chowdhury'), findsOneWidget);
      expect(find.textContaining('Seasonal Allergic Rhinitis'), findsOneWidget);
      expect(find.text('Completed • Rx Issued'), findsWidgets);

      // Tap View / Rx
      await tester.tap(find.text('View / Rx').first);
      await tester.pumpAndSettle();
      expect(find.text('Digital Prescription (Rx)'), findsOneWidget);
      expect(find.text('Patient: Fahim Chowdhury'), findsOneWidget);
    });

    testWidgets('6. Setting Tab: Verification card removed from Settings, practice schedule editors and Security logout work', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(initialTab: 2),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify the old "Verify Your Account" card has been removed from Settings
      expect(find.text('Verify Your Account'), findsNothing);
      expect(find.byKey(const Key('verify_account_button')), findsNothing);

      // 2. Test Visiting Schedule Editor
      expect(find.text('Visiting Hours'), findsOneWidget);
      await tester.tap(find.text('Visiting Hours'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Visiting Schedule'), findsOneWidget);
      await tester.tap(find.text('Save Visiting Schedule'));
      await tester.pumpAndSettle();

      // 3. Test Primary Chamber Location Editor
      expect(find.text('Primary Chamber Location'), findsOneWidget);
      await tester.tap(find.text('Primary Chamber Location'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Primary Chamber Location'), findsOneWidget);
      await tester.tap(find.text('Save Chamber Location'));
      await tester.pumpAndSettle();

      // 4. Test Consultation Fee Editor
      expect(find.text('Consultation Fee'), findsOneWidget);
      await tester.tap(find.text('Consultation Fee'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Consultation Fees'), findsOneWidget);
      await tester.tap(find.text('Save Fee Structure'));
      await tester.pumpAndSettle();

      // 5. Verify Notifications & Alerts only shows the 2 kept toggles
      expect(find.text('New Patient Booking Alerts'), findsOneWidget);
      expect(find.text('Sound & Vibration'), findsOneWidget);
      expect(find.text('Urgent Symptom Alerts'), findsNothing);
      expect(find.text('Patient Direct Messages'), findsNothing);

      // 6. Test Security section: Change Password & Logout button inside Security
      expect(find.text('Security'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.byKey(const Key('doctor_dashboard_logout_button')), findsOneWidget);
    });

    testWidgets('7. Professional Under Verification card shows on Dashboard after submission and mandatory sheet hides close button', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Simulate submitted verification ('pending' with BMDC number)
      await AppointmentsStateController().submitDoctorVerification(
        fullName: 'Dr. Pritom Dey',
        bmdcNumber: 'A-91234',
        degrees: 'MBBS',
        medicalInstitution: 'Dhaka Medical College',
        specialty: 'Medicine',
        chamberHospital: 'Dhaka Medical College Hospital',
        consultationMode: 'Online Video Consultation',
        verificationDocs: const ['BMDC Certificate: cert.jpg'],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify professional under verification card renders on Overview tab
      expect(find.byKey(const Key('doctor_under_verification_banner')), findsOneWidget);
      expect(find.text('Account Under Verification'), findsOneWidget);
      expect(find.text('IN REVIEW'), findsOneWidget);
      expect(find.textContaining('A-91234'), findsOneWidget);
      expect(find.text('Refresh Verification Status'), findsOneWidget);

      // Verify mandatory DoctorVerificationSheet hides the close (X) icon
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: DoctorVerificationSheet(isMandatory: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('REQUIRED FOR DOCTOR ACCESS'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    });

    testWidgets('8. Verified status banner appears only once and stays hidden on subsequent visits', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      AppointmentsStateController().updateDoctorPracticeSettings(
        fullName: 'Dr. Pritom Dey',
        bmdcNumber: '1234423',
        verificationStatus: 'verified',
      );

      // 1st visit after approval: banner is shown once
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctor_verified_status_strip')), findsOneWidget);
      expect(find.text('BMDC Verified Practitioner'), findsOneWidget);

      // 2nd visit (re-entering dashboard): banner must NOT appear again
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('doctor_verified_status_strip')), findsNothing);
    });

    testWidgets('9. Setting Tab: Visiting schedule editor interactive day chips and preset selection', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(initialTab: 2),
        ),
      );
      await tester.pumpAndSettle();

      // Open visiting schedule editor
      await tester.tap(find.text('Visiting Hours'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Visiting Schedule'), findsOneWidget);
      expect(find.text('Visiting Days'), findsOneWidget);

      // Verify weekday chips are present
      expect(find.text('Sat'), findsOneWidget);
      expect(find.text('Sun'), findsOneWidget);
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);
      expect(find.text('Wed'), findsOneWidget);
      expect(find.text('Thu'), findsOneWidget);
      expect(find.text('Fri'), findsOneWidget);

      // Verify presets are present
      expect(find.text('Everyday'), findsOneWidget);
      expect(find.text('Mon - Fri'), findsOneWidget);

      // Tap 'Everyday' preset chip
      await tester.tap(find.text('Everyday'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Schedule: Everyday'), findsOneWidget);

      // Tap 'Fri' chip to toggle Friday off
      await tester.tap(find.text('Fri'));
      await tester.pumpAndSettle();
      expect(find.text('Schedule: Sat - Thu'), findsOneWidget);

      // Save
      await tester.tap(find.text('Save Visiting Schedule'));
      await tester.pumpAndSettle();

      expect(AppointmentsStateController().doctorProfile.visitingDays, 'Sat - Thu');
    });

    testWidgets('10. Setting Tab: Visiting schedule editor warns about leftover minutes and offers 1-tap alignment', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(initialTab: 2),
        ),
      );
      await tester.pumpAndSettle();

      // Open visiting schedule editor
      await tester.tap(find.text('Visiting Hours'));
      await tester.pumpAndSettle();

      // Enter 01:00 PM to 08:20 PM (14 full 30-min slots + 20 min leftover)
      await tester.enterText(
        find.byKey(const Key('visiting_start_time_field')),
        '01:00 PM',
      );
      await tester.enterText(
        find.byKey(const Key('visiting_end_time_field')),
        '08:20 PM',
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('14 full slots (30 min each) • Last slot ends at 08:00 PM'),
        findsOneWidget,
      );
      expect(find.textContaining('Remaining 20 min'), findsOneWidget);
      expect(find.text('End at 08:00 PM'), findsOneWidget);
      expect(find.text('Extend to 08:30 PM'), findsOneWidget);

      // Tap quick-align chip to extend to 08:30 PM -> becomes exact 15 slots
      await tester.tap(find.text('Extend to 08:30 PM'));
      await tester.pumpAndSettle();

      expect(find.text('15 bookable slots/day (30 min each)'), findsOneWidget);

      // Save and verify persisted end time
      await tester.tap(find.text('Save Visiting Schedule'));
      await tester.pumpAndSettle();

      expect(AppointmentsStateController().doctorProfile.visitingStartTime, '01:00 PM');
      expect(AppointmentsStateController().doctorProfile.visitingEndTime, '08:30 PM');
    });

    testWidgets('11. Setting Tab: New Patient Booking Alerts & Sound/Vibration toggles persist and control live alerts', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Reset preferences to enabled before testing
      AppointmentsStateController().updateDoctorPracticeSettings(
        notifyNewBookings: true,
        notifySoundVibration: true,
      );

      final receivedBanners = <AppNotificationModel>[];
      final pushCtrl = PushNotificationController();
      pushCtrl.setForegroundPushHandler(receivedBanners.add);
      addTearDown(() => pushCtrl.setForegroundPushHandler(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(initialTab: 2),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Toggle "New Patient Booking Alerts" OFF
      final bookingSwitch = find.byKey(const Key('doctor_booking_alerts_switch'));
      await tester.ensureVisible(bookingSwitch);
      await tester.tap(bookingSwitch);
      await tester.pumpAndSettle();

      expect(AppointmentsStateController().doctorProfile.notifyNewBookings, isFalse);
      expect(pushCtrl.newBookingAlertsEnabled, isFalse);

      // Incoming booking notification should be suppressed while OFF
      pushCtrl.deliverLocalPushNotification(
        AppNotificationModel(
          id: 'NOTIF-APT-SUPPRESSED-1',
          userId: 'doc-1',
          type: 'new_appointment_booking',
          title: 'New Patient Booking',
          body: 'Suppressed test booking',
          requestId: 'APT-1',
          createdAt: DateTime.now(),
        ),
      );
      expect(receivedBanners, isEmpty);

      // 2. Toggle "New Patient Booking Alerts" back ON and "Sound & Vibration" OFF
      await tester.tap(bookingSwitch);
      await tester.pumpAndSettle();
      expect(AppointmentsStateController().doctorProfile.notifyNewBookings, isTrue);
      expect(pushCtrl.newBookingAlertsEnabled, isTrue);

      final soundSwitch = find.byKey(const Key('doctor_sound_vibration_switch'));
      await tester.ensureVisible(soundSwitch);
      await tester.tap(soundSwitch);
      await tester.pumpAndSettle();

      expect(AppointmentsStateController().doctorProfile.notifySoundVibration, isFalse);
      expect(pushCtrl.soundAndVibrationEnabled, isFalse);

      // Deliver booking notification in silent mode: banner arrives, feedback does NOT trigger
      final feedbackBeforeSilent = pushCtrl.feedbackTriggerCount;
      pushCtrl.deliverLocalPushNotification(
        AppNotificationModel(
          id: 'NOTIF-APT-SILENT-2',
          userId: 'doc-1',
          type: 'new_appointment_booking',
          title: 'New Patient Booking',
          body: 'Silent mode booking',
          requestId: 'APT-2',
          createdAt: DateTime.now(),
        ),
      );
      expect(receivedBanners.length, 1);
      expect(pushCtrl.feedbackTriggerCount, feedbackBeforeSilent);

      // 3. Re-enable Sound & Vibration -> feedback triggers on preview & next booking alert
      await tester.tap(soundSwitch);
      await tester.pumpAndSettle();
      expect(pushCtrl.soundAndVibrationEnabled, isTrue);
      final feedbackAfterToggle = pushCtrl.feedbackTriggerCount;
      expect(feedbackAfterToggle, greaterThan(feedbackBeforeSilent));

      pushCtrl.deliverLocalPushNotification(
        AppNotificationModel(
          id: 'NOTIF-APT-LOUD-3',
          userId: 'doc-1',
          type: 'new_appointment_booking',
          title: 'New Patient Booking',
          body: 'Sound & vibration booking',
          requestId: 'APT-3',
          createdAt: DateTime.now(),
        ),
      );
      expect(receivedBanners.length, 2);
      expect(pushCtrl.feedbackTriggerCount, greaterThan(feedbackAfterToggle));
    });

    testWidgets('12. Patient booking lands directly in Doctor Dashboard Upcoming queue and Clinical Experience editor saves', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Simulate a patient booking an appointment
      final booked = await AppointmentsStateController().bookAppointment(
        doctorId: 'doc-live-test',
        doctorName: 'Dr. Pritom Dey',
        specialty: 'Medicine',
        doctorAvatar: '',
        dateTime: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '01:00 PM – 01:30 PM',
        chamberOrHospital: 'Labaid Hospital, Dhanmondi',
        symptomsSummary: 'Persistent headache for 2 days',
        consultationFee: 1000,
      );
      expect(booked, isNotNull);

      // 2. Open Doctor Dashboard -> Appointment tab (tab 1) and verify booked appointment is listed
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DoctorDashboardScreen(initialTab: 1),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('01:00 PM – 01:30 PM'), findsWidgets);
      expect(find.textContaining('Persistent headache for 2 days'), findsOneWidget);

      // 3. Switch to Setting tab and update Clinical Experience
      await tester.tap(find.text('Setting'));
      await tester.pumpAndSettle();

      final expTile = find.text('Clinical Experience');
      await tester.ensureVisible(expTile);
      await tester.tap(expTile);
      await tester.pumpAndSettle();

      expect(find.text('Edit Clinical Experience'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('settings_experience_years_field')),
        '4',
      );
      await tester.tap(find.text('Save Experience'));
      await tester.pumpAndSettle();

      expect(AppointmentsStateController().doctorProfile.experienceYears, 4);
      expect(find.text('4 Years of practice'), findsOneWidget);
    });
  });
}

