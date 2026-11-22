import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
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

      // Verify doctor header details
      expect(find.text(sampleDoctor.name), findsOneWidget);
      expect(find.text(sampleDoctor.specialty), findsOneWidget);
      expect(find.text('BMDC Verified'), findsOneWidget);
      expect(find.textContaining('Demo'), findsNothing);
      expect(find.text(sampleDoctor.bmdcRegNumber), findsNothing);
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

      // Select a time slot
      await tester.tap(find.text('08:00 PM'));
      await tester.pumpAndSettle();

      // Type symptoms in the symptoms text field
      final symptomsField = find.byType(TextField);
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
}
