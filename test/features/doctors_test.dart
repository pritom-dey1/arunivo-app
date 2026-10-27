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
      expect(find.text('Request Appointment'), findsOneWidget);

      // Tap Request Appointment CTA
      await tester.tap(find.text('Request Appointment'));
      await tester.pumpAndSettle();

      // Verify placeholder bottom sheet appears
      expect(find.text('Appointment Booking'), findsOneWidget);
      expect(find.text('Understood'), findsOneWidget);

      // Dismiss bottom sheet
      await tester.tap(find.text('Understood'));
      await tester.pumpAndSettle();

      expect(find.text('Appointment Booking'), findsNothing);
    },
  );
}
