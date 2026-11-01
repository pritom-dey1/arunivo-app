import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arunivo_app/app/main_shell.dart';
import 'package:arunivo_app/app/widgets/arunivo_bottom_nav_bar.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/appointments/data/appointments_state_controller.dart';
import 'package:arunivo_app/features/blood_requests/data/blood_state_controller.dart';
import 'package:arunivo_app/features/blood_requests/data/models/blood_request_model.dart';
import 'package:arunivo_app/features/dashboard/data/user_profile_controller.dart';
import 'package:arunivo_app/features/dashboard/presentation/screens/patient_dashboard_screen.dart';
import 'package:arunivo_app/features/dashboard/presentation/widgets/dashboard_bottom_nav_bar.dart';
import 'package:arunivo_app/features/doctors/presentation/screens/doctor_listing_screen.dart';
import 'package:arunivo_app/features/auth/presentation/screens/auth_screen.dart';

void main() {
  setUp(() {
    AppointmentsStateController().resetSampleData();
    BloodStateController().resetDemoState();
    UserProfileController().resetDemoProfile();
  });

  void configureTestSize(
    WidgetTester tester, {
    Size size = const Size(500, 1200),
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Widget buildTestApp({double textScale = 1.0}) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MainShell(),
      ),
    );
  }

  Finder findNavTab(String label) {
    return find.descendant(
      of: find.byType(DashboardBottomNavBar),
      matching: find.text(label),
    );
  }

  group('Patient Dashboard Contextual Navigation & Experience Tests', () {
    testWidgets(
      '1. Main shell uses 4 destinations; Profile avatar enters Dashboard',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        // Verify MainShell has exactly 4 bottom nav destinations
        expect(find.byType(ArunivoBottomNavBar), findsOneWidget);
        expect(find.byType(DashboardBottomNavBar), findsNothing);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Doctors'), findsOneWidget);
        expect(find.text('Blood'), findsOneWidget);
        expect(find.text('Community'), findsOneWidget);

        // Tap profile avatar to enter Dashboard
        final avatarFinder = find.byKey(const Key('home_profile_avatar'));
        expect(avatarFinder, findsOneWidget);
        await tester.tap(avatarFinder);
        await tester.pumpAndSettle();

        // Verify Dashboard is mounted with its OWN contextual bottom navigation bar
        expect(find.byType(PatientDashboardScreen), findsOneWidget);
        expect(find.byType(DashboardBottomNavBar), findsOneWidget);
        // Main bottom nav is hidden/uncovered underneath
        expect(find.byType(ArunivoBottomNavBar), findsNothing);
      },
    );

    testWidgets(
      '2. Dashboard opens on Overview tab by default with 4 destinations: Dashboard, Appointment, Blood, Setting',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Exactly 4 bottom destinations
        expect(findNavTab('Dashboard'), findsOneWidget);
        expect(findNavTab('Appointment'), findsOneWidget);
        expect(findNavTab('Blood'), findsOneWidget);
        expect(findNavTab('Setting'), findsOneWidget);

        // Default landing is Dashboard overview tab with clean header
        expect(find.text('Reze'), findsOneWidget);
        expect(find.text('Good Morning,'), findsOneWidget);
        expect(find.text('Upcoming Appointment'), findsOneWidget);
        expect(find.text('Voluntary Blood Support'), findsOneWidget);
      },
    );

    testWidgets('3. Appointments tab filter switching & details modal sheet', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home_profile_avatar')));
      await tester.pumpAndSettle();

      // Switch to Appointment tab
      await tester.tap(findNavTab('Appointment'));
      await tester.pumpAndSettle();

      expect(find.text('My appointments'), findsOneWidget);

      // Switch to History sub-tab
      await tester.tap(find.text('History (2)'));
      await tester.pumpAndSettle();

      // Filter by 'Past (1)'
      await tester.tap(find.text('Past (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Dr. Nusrat Jahan'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);

      // Filter by 'Cancelled (1)'
      await tester.tap(find.text('Cancelled (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsWidgets);

      // Switch to Prescription sub-tab
      await tester.tap(find.text('Prescription (2)'));
      await tester.pumpAndSettle();

      expect(find.text('Dr. Nusrat Jahan'), findsOneWidget);
      expect(find.text('3 Medications prescribed'), findsOneWidget);

      // Switch back to 'Upcoming (1)'
      await tester.tap(find.text('Upcoming (1)'));
      await tester.pumpAndSettle();

      // Tap 'View details' on upcoming appointment
      final viewDetailsFinder = find.text('View details').first;
      await tester.tap(viewDetailsFinder);
      await tester.pumpAndSettle();

      expect(find.text('Appointment Details'), findsOneWidget);
      expect(find.text('Status Timeline'), findsOneWidget);
      expect(find.text('Join Consultation'), findsOneWidget);

      // Close modal
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    });

    testWidgets(
      '4. Overview tab care shortcuts switch tabs and open spotlights',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Tap on 'View all (3)' shortcut from overview
        expect(find.text('Upcoming Appointment'), findsOneWidget);
        await tester.tap(find.text('View all (3)'));
        await tester.pumpAndSettle();

        // Switched to Appointment tab
        expect(find.text('My appointments'), findsOneWidget);

        // Switch back to Dashboard tab
        await tester.tap(findNavTab('Dashboard'));
        await tester.pumpAndSettle();

        expect(find.text('Reze'), findsOneWidget);
      },
    );

    testWidgets('5. Tab 2: Blood tab lists local requests and opens details', (
      WidgetTester tester,
    ) async {
      configureTestSize(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home_profile_avatar')));
      await tester.pumpAndSettle();

      // Switch to Blood tab
      await tester.tap(findNavTab('Blood'));
      await tester.pumpAndSettle();

      expect(find.text('My blood requests'), findsOneWidget);
      expect(find.text('Create request'), findsOneWidget);
      expect(
        find.text('Chattogram Medical College Hospital (CMCH)'),
        findsOneWidget,
      );

      // Tap 'View details'
      await tester.tap(find.text('View details').first);
      await tester.pumpAndSettle();

      // Verify navigated to RequestDetailsScreen
      expect(find.text('Request Details'), findsOneWidget);

      // Tap back in RequestDetailsScreen
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.text('My blood requests'), findsOneWidget);
    });

    testWidgets(
      '6. Overview donor reflects State A (Unregistered) and State B (Registered)',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Initially State A: Not registered
        expect(find.text('Available'), findsOneWidget);

        // Simulate saving a donor profile
        BloodStateController().saveDonorProfile(
          DonorProfileModel(
            fullName: 'Pritom Dey',
            phone: '+880 1812-345678',
            district: 'Chattogram',
            area: 'Panchlaish',
            bloodGroup: 'O+',
            registeredAt: DateTime.now(),
          ),
        );
        await tester.pumpAndSettle();

        // Now State B: Registered profile indicated on overview cards
        expect(find.text('Registered'), findsWidgets);
      },
    );

    testWidgets(
      '7. Tab 3: Setting tab displays groups, notification toggles, and privacy',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Switch to Setting tab
        await tester.tap(findNavTab('Setting'));
        await tester.pumpAndSettle();

        expect(find.text('Settings & preferences'), findsOneWidget);
        expect(find.text('Account'), findsOneWidget);
        expect(find.text('Personal Information'), findsOneWidget);
        expect(find.text('Preferences'), findsOneWidget);
        expect(find.text('Appointment Reminders'), findsOneWidget);
        expect(find.text('Blood Urgency Alerts'), findsOneWidget);
        expect(find.text('Privacy & Support'), findsOneWidget);

        // Toggle a notification switch
        final reminderSwitch = find.widgetWithText(
          SwitchListTile,
          'Appointment Reminders',
        );
        expect(reminderSwitch, findsOneWidget);
        await tester.tap(reminderSwitch);
        await tester.pump();

        expect(
          find.text('Appointment reminders disabled (Local demo setting)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '8. Home action exits Dashboard and restores main Home navigation',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        expect(find.byType(PatientDashboardScreen), findsOneWidget);

        // Tap Home action button
        final homeBtn = find.byTooltip('Back to Home');
        expect(homeBtn, findsOneWidget);
        await tester.tap(homeBtn);
        await tester.pumpAndSettle();

        // Verify returned back to Home screen and main navigation restored
        expect(find.byType(PatientDashboardScreen), findsNothing);
        expect(find.byType(ArunivoBottomNavBar), findsOneWidget);
        expect(find.text('Care starts with a connection.'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Doctors'), findsOneWidget);
        expect(find.text('Blood'), findsOneWidget);
        expect(find.text('Community'), findsOneWidget);
      },
    );

    testWidgets(
      '9. Empty appointment state Find a doctor navigates to Doctors tab',
      (WidgetTester tester) async {
        configureTestSize(tester);
        // Clear appointments so empty state renders
        AppointmentsStateController().cancelAppointment('APT-101', 'Test');
        AppointmentsStateController().cancelAppointment('APT-102', 'Test');

        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Empty upcoming view on Overview Tab
        expect(find.text('No upcoming appointments'), findsOneWidget);
        final findDoctorBtn = find.text('Find Doctor');
        await tester.ensureVisible(findDoctorBtn);
        await tester.tap(findDoctorBtn);
        await tester.pumpAndSettle();

        // Successfully switched to Doctors tab in MainShell
        expect(find.byType(PatientDashboardScreen), findsNothing);
        expect(find.byType(DoctorListingScreen), findsOneWidget);
      },
    );

    testWidgets('10. Responsive layout on small screen and 1.5x large text', (
      WidgetTester tester,
    ) async {
      // Test on standard mobile size with 1.5x text scale
      configureTestSize(tester, size: const Size(400, 900));
      await tester.pumpWidget(buildTestApp(textScale: 1.5));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home_profile_avatar')));
      await tester.pumpAndSettle();

      expect(find.byType(PatientDashboardScreen), findsOneWidget);
      expect(find.byType(DashboardBottomNavBar), findsOneWidget);
      expect(find.text('Reze'), findsOneWidget);
    });

    testWidgets(
      '11. Doctor review flow allows submitting rating and feedback for completed visits',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Switch to Appointment tab -> History sub-tab
        await tester.tap(findNavTab('Appointment'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('History (2)'));
        await tester.pumpAndSettle();

        // Tap on 'Review' button for Dr. Nusrat Jahan
        expect(find.text('Review'), findsOneWidget);
        await tester.tap(find.text('Review'));
        await tester.pumpAndSettle();

        // Verify DoctorReviewSheet opened
        expect(find.text('Rate & Review Doctor'), findsOneWidget);
        expect(find.text('Listened attentively'), findsOneWidget);

        // Select a quick tag
        await tester.tap(find.text('Listened attentively'));
        await tester.pumpAndSettle();

        // Submit review
        await tester.tap(find.text('Submit Review'));
        await tester.pumpAndSettle();

        // Verify review recorded and rating badge is displayed on card
        expect(find.text('Rate & Review Doctor'), findsNothing);
        expect(find.textContaining('5.0'), findsOneWidget);
        expect(find.text('Edit'), findsOneWidget);
      },
    );

    testWidgets(
      '12. Setting tab profile editing, avatar selection, and location updates',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Switch to Setting tab
        await tester.tap(findNavTab('Setting'));
        await tester.pumpAndSettle();

        // Verify Hero profile details
        expect(find.text('Reze Chowdhury'), findsOneWidget);
        expect(find.text('24 Yrs'), findsOneWidget);
        expect(find.text('Banani, Dhaka'), findsOneWidget);

        // Tap 'Edit Info' quick action
        await tester.tap(find.text('Edit Info'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Profile Information'), findsOneWidget);
        expect(find.text('Update your name, age, gender, and location.'), findsOneWidget);

        // Edit full name and age
        final nameField = find.widgetWithText(TextFormField, 'Reze Chowdhury');
        await tester.enterText(nameField, 'Ayesha Rahman');
        final ageField = find.widgetWithText(TextFormField, '24');
        await tester.enterText(ageField, '27');

        // Save profile
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();

        // Verify profile updated instantly
        expect(find.text('Ayesha Rahman'), findsOneWidget);
        expect(find.text('27 Yrs'), findsOneWidget);

        // Tap 'Set Location' quick action
        await tester.tap(find.text('Set Location'));
        await tester.pumpAndSettle();

        expect(find.text('Set your primary district and area across Bangladesh.'), findsOneWidget);
        final areaField = find.widgetWithText(TextFormField, 'Banani');
        await tester.enterText(areaField, 'Gulshan-2');

        await tester.tap(find.text('Save Location'));
        await tester.pumpAndSettle();

        expect(find.text('Gulshan-2, Dhaka'), findsOneWidget);

        // Tap avatar to open AvatarPickerSheet
        await tester.tap(find.bySemanticsLabel('Change profile picture'));
        await tester.pumpAndSettle();

        expect(find.text('Profile Photo'), findsOneWidget);
        expect(find.text('Take a photo'), findsOneWidget);
        expect(find.text('Choose from Gallery'), findsOneWidget);

        // Tap Tanvir preset avatar
        await tester.tap(find.text('Tanvir'));
        await tester.pumpAndSettle();

        expect(find.text('Preset avatar updated!'), findsOneWidget);
      },
    );

    testWidgets(
      '13. Setting tab logout dialog confirms and navigates to Login screen',
      (WidgetTester tester) async {
        configureTestSize(tester);
        await tester.pumpWidget(buildTestApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('home_profile_avatar')));
        await tester.pumpAndSettle();

        // Switch to Setting tab
        await tester.tap(findNavTab('Setting'));
        await tester.pumpAndSettle();

        // Scroll down to Session Actions
        await tester.drag(
          find.text('Settings & preferences'),
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();

        // Tap Log out
        expect(find.text('Log out'), findsOneWidget);
        await tester.tap(find.text('Log out'));
        await tester.pumpAndSettle();

        // Verify confirmation dialog
        expect(find.text('Confirm Logout'), findsOneWidget);
        expect(
          find.text(
            'Are you sure you want to log out of your Arunivo patient session? You can return anytime.',
          ),
          findsOneWidget,
        );

        // Tap confirm 'Log out' button
        final dialogLogoutBtn = find.widgetWithText(FilledButton, 'Log out');
        await tester.tap(dialogLogoutBtn);
        await tester.pumpAndSettle();

        // Verify navigated to AuthScreen and removed from dashboard and home
        expect(find.byType(PatientDashboardScreen), findsNothing);
        expect(find.byType(MainShell), findsNothing);
        expect(find.byType(ArunivoBottomNavBar), findsNothing);
        expect(find.byType(AuthScreen), findsOneWidget);
        expect(find.text('Welcome back'), findsOneWidget);
      },
    );
  });
}
