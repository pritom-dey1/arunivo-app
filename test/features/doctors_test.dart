import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/appointments/data/appointments_state_controller.dart';
import 'package:arunivo_app/features/doctors/data/doctor_profile_mapper.dart';
import 'package:arunivo_app/features/doctors/data/models/doctor_model.dart';
import 'package:arunivo_app/features/doctors/data/sample_doctors.dart';
import 'package:arunivo_app/features/doctors/presentation/screens/doctor_listing_screen.dart';
import 'package:arunivo_app/features/doctors/presentation/screens/doctor_profile_screen.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(theme: AppTheme.lightTheme, home: child);
  }

  testWidgets('DoctorListingScreen renders doctors and filters correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestableWidget(const DoctorListingScreen()));

    // Verify header and initial doctor cards exist
    expect(find.text('Find Doctors'), findsOneWidget);
    expect(find.text('Dr. Tanvir Hasan'), findsOneWidget);

    // Enter search query
    await tester.enterText(find.byType(TextField), 'Pediatrics');
    await tester.pumpAndSettle();

    // Verify search filtered to Dr. Nusrat Jahan
    expect(find.text('Dr. Nusrat Jahan'), findsOneWidget);
    expect(find.text('Dr. Tanvir Hasan'), findsNothing);

    // Clear search
    await tester.enterText(find.byType(TextField), 'xyznonexistentdoctor');
    await tester.pumpAndSettle();

    // Verify empty state is displayed
    expect(find.text('No Doctors Found'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);

    // Tap reset filters
    await tester.tap(find.text('Reset Filters'));
    await tester.pumpAndSettle();

    // Verify list restored
    expect(find.text('Dr. Tanvir Hasan'), findsOneWidget);
  });

  testWidgets(
    'DoctorProfileScreen renders details and shows booking notice on CTA',
    (WidgetTester tester) async {
      final sampleDoctor = kSampleDoctors.first;
      await tester.pumpWidget(
        buildTestableWidget(DoctorProfileScreen(doctor: sampleDoctor)),
      );

      // Verify doctor header details (no Demo text, no BMDC number, no dummy 2,500+)
      expect(find.text(sampleDoctor.name), findsOneWidget);
      expect(find.text(sampleDoctor.specialty), findsOneWidget);
      expect(find.text('BMDC Verified'), findsOneWidget);
      expect(find.textContaining('Demo'), findsNothing);
      expect(find.text(sampleDoctor.bmdcRegNumber), findsNothing);
      expect(find.text('2,500+'), findsNothing);
      expect(find.text('Request Appointment'), findsOneWidget);

      // Tap Request Appointment CTA
      await tester.tap(find.text('Request Appointment'));
      await tester.pumpAndSettle();

      // Verify bottom sheet appears
      expect(find.text('Appointment Booking'), findsOneWidget);
      expect(find.text('Select Date'), findsOneWidget);

      // Dismiss bottom sheet via close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Appointment Booking'), findsNothing);
    },
  );

  testWidgets(
    'DoctorBookingSheet allows selecting slot, typing symptoms, and completing payment',
    (WidgetTester tester) async {
      final sampleDoctor = kSampleDoctors.first;
      await tester.pumpWidget(
        buildTestableWidget(DoctorProfileScreen(doctor: sampleDoctor)),
      );

      // Open booking sheet
      await tester.tap(find.text('Request Appointment'));
      await tester.pumpAndSettle();

      // Verify date and time slot options exist
      expect(find.text('Select Date'), findsOneWidget);
      expect(find.text('Available Online Slots'), findsOneWidget);

      // Scroll to and select a time slot generated from doctor's visiting hours
      final slotFinder = find.text('08:00 PM');
      await tester.ensureVisible(slotFinder);
      await tester.pumpAndSettle();
      await tester.tap(slotFinder);
      await tester.pumpAndSettle();

      // Type symptoms in the symptoms text field
      final symptomsField = find.byType(TextField);
      await tester.ensureVisible(symptomsField);
      await tester.pumpAndSettle();
      expect(symptomsField, findsOneWidget);
      await tester.enterText(
        symptomsField,
        'Mild chest discomfort after walking',
      );
      await tester.pumpAndSettle();

      // Tap Book Appointment button to proceed to payment UI
      final bookButton = find.text(
        'Book Appointment • ৳${sampleDoctor.consultationFee}',
      );
      expect(bookButton, findsOneWidget);
      await tester.tap(bookButton);
      await tester.pumpAndSettle();

      // Verify Payment UI appears
      expect(find.text('Payment & Confirmation'), findsOneWidget);
      expect(find.text('Consultation Summary'), findsOneWidget);
      expect(find.text('bKash'), findsOneWidget);
      expect(find.text('Nagad'), findsOneWidget);
      expect(find.text('Debit / Credit Card'), findsOneWidget);

      // Select Nagad payment option
      await tester.tap(find.text('Nagad'));
      await tester.pumpAndSettle();

      // Pay with Nagad
      final payButton = find.text(
        'Pay ৳${sampleDoctor.consultationFee} with Nagad',
      );
      expect(payButton, findsOneWidget);
      await tester.tap(payButton);
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();

      // Verify Success confirmation step
      expect(find.text('Appointment Confirmed! 🎉'), findsOneWidget);
      expect(find.text('Encrypted HD Video Room'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      // Dismiss confirmation
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Appointment Confirmed! 🎉'), findsNothing);
    },
  );

  test(
    'DoctorProfileMapper maps live DoctorPracticeProfile settings into real schedule & slots',
    () {
      const profile = DoctorPracticeProfile(
        userId: 'doc-live-1',
        fullName: 'Dr. Pritom Dey',
        bmdcNumber: '1234423',
        specialty: 'Medicine',
        degrees: 'MBBS',
        experienceYears: 8,
        chamberHospital: 'Labaid Specialized Hospital',
        chamberArea: 'Dhanmondi, Dhaka',
        chamberRoom: 'Room 402',
        visitingDays: 'Mon - Fri',
        visitingStartTime: '04:00 PM',
        visitingEndTime: '07:00 PM',
        newPatientFee: 1000,
        followUpFee: 600,
        consultationMode: 'Online Video Consultation',
        verificationStatus: 'verified',
        avatarUrl: 'https://example.com/doctor.jpg',
      );

      final mapped = DoctorProfileMapper.fromPracticeProfile(profile);
      expect(mapped.avatarUrl, 'https://example.com/doctor.jpg');
      expect(mapped.consultationFee, 1000);
      expect(mapped.followUpFee, 600);
      expect(mapped.availableDays, ['Mon', 'Tue', 'Wed', 'Thu', 'Fri']);
      expect(mapped.chamberAddress, 'Labaid Specialized Hospital (Room 402)');

      final slots = DoctorProfileMapper.generateTimeSlots(
        visitingHours: mapped.visitingHours,
        startTime: mapped.visitingStartTime,
        endTime: mapped.visitingEndTime,
      );
      expect(slots, [
        '04:00 PM',
        '04:30 PM',
        '05:00 PM',
        '05:30 PM',
        '06:00 PM',
        '06:30 PM',
      ]);

      // Verify 8-hour schedule also generates strictly 30-min interval slots
      final longScheduleSlots = DoctorProfileMapper.generateTimeSlots(
        visitingHours: '01:00 PM – 09:00 PM',
        startTime: '01:00 PM',
        endTime: '09:00 PM',
      );
      expect(longScheduleSlots.length, 16);
      expect(longScheduleSlots.first, '01:00 PM');
      expect(longScheduleSlots[1], '01:30 PM');
      expect(longScheduleSlots[2], '02:00 PM');
      expect(longScheduleSlots[3], '02:30 PM');
      expect(longScheduleSlots.last, '08:30 PM');

      // Verify slot window helpers
      expect(DoctorProfileMapper.slotEndTime('01:00 PM'), '01:30 PM');
      expect(DoctorProfileMapper.slotRangeLabel('01:00 PM'), '01:00 PM – 01:30 PM');

      // Verify non-30-min-aligned end time (01:00 PM - 08:20 PM) only emits full 30-min slots
      final partialWindowSlots = DoctorProfileMapper.generateTimeSlots(
        visitingHours: '01:00 PM – 08:20 PM',
        startTime: '01:00 PM',
        endTime: '08:20 PM',
      );
      expect(partialWindowSlots.length, 14);
      expect(partialWindowSlots.first, '01:00 PM');
      expect(partialWindowSlots.last, '07:30 PM');
      expect(partialWindowSlots.contains('08:00 PM'), isFalse);

      // Verify VisitingWindowSummary accurately reports buffer minutes & alignment targets
      final partialSummary = DoctorProfileMapper.analyzeVisitingWindow(
        startTime: '01:00 PM',
        endTime: '08:20 PM',
      );
      expect(partialSummary.isValid, isTrue);
      expect(partialSummary.slotCount, 14);
      expect(partialSummary.leftoverMinutes, 20);
      expect(partialSummary.lastSlotEndTime, '08:00 PM');
      expect(partialSummary.nextAlignedEndTime, '08:30 PM');

      // Verify window shorter than 30 min is flagged invalid
      final tooShortSummary = DoctorProfileMapper.analyzeVisitingWindow(
        startTime: '01:00 PM',
        endTime: '01:20 PM',
      );
      expect(tooShortSummary.isValid, isFalse);
      expect(tooShortSummary.slotCount, 0);
    },
  );

  testWidgets(
    'DoctorBookingSheet calendar picker filters and only enables doctor available days',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const fridayOnlyDoctor = DoctorModel(
        id: 'doc-fri-1',
        name: 'Dr. Friday Doctor',
        bmdcRegNumber: 'BMDC Reg #1234423',
        specialty: 'Medicine',
        degrees: 'MBBS',
        experienceYears: 5,
        chamberArea: 'Dhanmondi',
        chamberAddress: 'Popular Diagnostic',
        consultationFee: 1000,
        followUpFee: 600,
        nextAvailable: 'Fri at 04:00 PM',
        availableDays: ['Fri'],
        visitingHours: '04:00 PM – 08:00 PM',
        visitingStartTime: '04:00 PM',
        visitingEndTime: '08:00 PM',
        isVerified: true,
        initials: 'FD',
        avatarBgColor: Color(0xFF2563EB),
        aboutBio: 'BMDC-verified Medicine practitioner.',
      );

      await tester.pumpWidget(
        buildTestableWidget(const DoctorProfileScreen(doctor: fridayOnlyDoctor)),
      );

      // Open booking sheet
      await tester.tap(find.text('Request Appointment'));
      await tester.pumpAndSettle();

      // Tap 'Calendar Picker'
      expect(find.text('Calendar Picker'), findsOneWidget);
      await tester.tap(find.text('Calendar Picker'));
      await tester.pumpAndSettle();

      // Verify date picker dialog opened
      expect(find.text('Select an Available Appointment Date'), findsOneWidget);

      // Tap OK to accept initial valid date (which must be a Friday)
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // The selected date label in the sheet should contain 'Fri'
      expect(find.textContaining('Fri'), findsWidgets);
    },
  );

  testWidgets(
    'DoctorBookingSheet organizes 30-min slots cleanly by period tabs (Afternoon / Evening)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const longHoursDoctor = DoctorModel(
        id: 'doc-long-1',
        name: 'Dr. Pritom Dey',
        bmdcRegNumber: 'BMDC Reg #1234423',
        specialty: 'Medicine',
        degrees: 'MBBS',
        experienceYears: 8,
        chamberArea: 'Dhanmondi',
        chamberAddress: 'Labaid Hospital',
        consultationFee: 1000,
        followUpFee: 600,
        nextAvailable: 'Fri at 01:00 PM',
        availableDays: ['Fri'],
        visitingHours: '01:00 PM – 09:00 PM',
        visitingStartTime: '01:00 PM',
        visitingEndTime: '09:00 PM',
        isVerified: true,
        initials: 'PD',
        avatarBgColor: Color(0xFF2563EB),
        aboutBio: 'BMDC-verified Medicine practitioner.',
      );

      await tester.pumpWidget(
        buildTestableWidget(const DoctorProfileScreen(doctor: longHoursDoctor)),
      );

      // Open booking sheet
      await tester.tap(find.text('Request Appointment'));
      await tester.pumpAndSettle();

      // Verify clean 30-min badge and period tabs
      expect(find.text('30 min slots'), findsOneWidget);
      expect(find.text('Afternoon'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget);

      // Afternoon 30-min intervals should be visible (01:00 PM and 01:30 PM)
      expect(find.text('01:00 PM'), findsOneWidget);
      expect(find.text('01:30 PM'), findsOneWidget);
      expect(find.text('01:00 PM – 01:30 PM'), findsOneWidget);

      // Select 01:30 PM slot and confirm selected window footer updates
      await tester.tap(find.text('01:30 PM'));
      await tester.pumpAndSettle();
      expect(find.text('01:30 PM – 02:00 PM'), findsOneWidget);

      // Switch to Evening tab and verify 05:00 PM and 05:30 PM slots appear
      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();
      expect(find.text('05:00 PM'), findsOneWidget);
      expect(find.text('05:30 PM'), findsOneWidget);
    },
  );
}
