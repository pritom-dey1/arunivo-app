import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/doctor_verification/presentation/widgets/doctor_verification_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Doctor Verification Onboarding UI Tests', () {
    testWidgets('1. Verification sheet renders header, 3-step indicator, and Step 1 fields', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => DoctorVerificationSheet.show(context),
                  child: const Text('Open Verification'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open sheet
      await tester.tap(find.text('Open Verification'));
      await tester.pumpAndSettle();

      // Header & Progress Indicator
      expect(find.text('Doctor Verification'), findsOneWidget);
      expect(find.text('Complete your professional profile for review.'), findsOneWidget);
      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.text('Professional'), findsWidgets);
      expect(find.text('Documents'), findsOneWidget);
      expect(find.text('Practice'), findsOneWidget);

      // Step 1 fields
      expect(find.text('Full Legal Name'), findsOneWidget);
      expect(find.text('Enter your name as it appears on your BMDC registration.'), findsOneWidget);
      expect(find.text('Profile Photo'), findsOneWidget);
      expect(find.text('Primary Qualification'), findsOneWidget);
      expect(find.text('MBBS'), findsOneWidget);
      expect(find.text('BDS'), findsOneWidget);
      expect(find.text('BMDC Registration Number'), findsOneWidget);
      expect(find.text('Institution / Medical College'), findsOneWidget);
      expect(find.text('Years of Clinical Experience'), findsOneWidget);
      expect(find.text('Claimed Specialty'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('2. Step 1 validation displays inline errors for missing required fields', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => DoctorVerificationSheet.show(context),
                  child: const Text('Open Verification'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Verification'));
      await tester.pumpAndSettle();

      // Clear full name
      await tester.enterText(find.widgetWithText(TextField, 'Dr. Priya Dey'), '');
      await tester.pumpAndSettle();

      // Clear BMDC number
      await tester.enterText(find.widgetWithText(TextField, 'A-87291'), '');
      await tester.pumpAndSettle();

      // Tap Continue
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Verify inline error messages
      expect(find.text('Full legal name is required as per BMDC registration.'), findsOneWidget);
      expect(find.text('BMDC registration number is required.'), findsOneWidget);
    });

    testWidgets('3. Step 2 Documents: Reusable cards, demo selection, replace and remove actions', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => DoctorVerificationSheet.show(context),
                  child: const Text('Open Verification'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Verification'));
      await tester.pumpAndSettle();

      // Continue to Step 2
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Verify Step 2 header & info banner
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(find.text('Your documents will be used for professional verification.'), findsOneWidget);

      // Verify Document cards
      expect(find.text('BMDC Registration Certificate'), findsOneWidget);
      expect(find.text('Primary Degree Certificate'), findsOneWidget);
      expect(find.text('Specialty Qualification Proof'), findsOneWidget);

      // Remove a document to test placeholder state
      await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
      await tester.pumpAndSettle();

      expect(find.text('Choose Document'), findsOneWidget);

      // Open sample document dialog and select a demo file
      await tester.tap(find.text('Choose Document'));
      await tester.pumpAndSettle();

      expect(find.text('Select Demo Document'), findsOneWidget);
      expect(find.textContaining('UI Preview Only'), findsOneWidget);

      // Tap a sample file
      await tester.tap(find.text('bmdc_registration_certificate_official.pdf'));
      await tester.pumpAndSettle();

      // Verify document restored with preview state
      expect(find.text('Selected for preview'), findsWidgets);
      expect(find.text('Replace'), findsWidgets);
    });

    testWidgets('4. Step 3 Practice & Review: Summary cards, Edit triggers, declaration, and demo submission preview', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => DoctorVerificationSheet.show(context),
                  child: const Text('Open Verification'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Verification'));
      await tester.pumpAndSettle();

      // Advance from Step 1 to Step 2
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Advance from Step 2 to Step 3
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3 Header
      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(find.text('Practice'), findsWidgets);

      // Form & Review Summary
      expect(find.text('Consultation Mode'), findsOneWidget);
      expect(find.text('Application Summary'), findsOneWidget);
      expect(find.text('Professional Details'), findsOneWidget);
      expect(find.text('Submitted Documents'), findsOneWidget);
      expect(find.text('Practice & Consultation'), findsOneWidget);

      // Edit action triggers step navigation
      final editButtons = find.text('Edit');
      expect(editButtons, findsNWidgets(3));
      await tester.tap(editButtons.first); // Jump to Step 1
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 3'), findsOneWidget);

      // Return back to Step 3
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Try submitting without accepting declaration
      await tester.tap(find.text('Submit for Review'));
      await tester.pumpAndSettle();
      expect(
        find.text('You must confirm the accuracy of your credentials to proceed.'),
        findsOneWidget,
      );

      // Check declaration checkbox
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      // Submit for review
      await tester.tap(find.text('Submit for Review'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      // Verify Demo Submission Preview confirmation
      expect(find.text('Submission Preview'), findsOneWidget);
      expect(
        find.text('This is a UI preview. No information or documents have been submitted.'),
        findsOneWidget,
      );

      // Tap Done to close modal
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Verification sheet is closed
      expect(find.text('Doctor Verification'), findsNothing);
    });

    testWidgets('5. Discard changes confirmation dialog keeps editing or exits gracefully', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => DoctorVerificationSheet.show(context),
                  child: const Text('Open Verification'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Verification'));
      await tester.pumpAndSettle();

      // Modify a field to trigger change tracking
      await tester.enterText(find.widgetWithText(TextField, 'Dr. Priya Dey'), 'Dr. Priya Dey Updated');
      await tester.pumpAndSettle();

      // Tap close (X) button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Verify discard dialog
      expect(find.text('Discard your changes?'), findsOneWidget);
      expect(find.text('Keep Editing'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);

      // Tap Keep Editing
      await tester.tap(find.text('Keep Editing'));
      await tester.pumpAndSettle();
      expect(find.text('Doctor Verification'), findsOneWidget);

      // Tap close again and choose Discard
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      // Modal is closed
      expect(find.text('Doctor Verification'), findsNothing);
    });
  });
}
