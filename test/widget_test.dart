import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/main.dart';

void main() {
  testWidgets(
    'Arunivo app smoke test - launches splash and transitions to redesigned home',
    (WidgetTester tester) async {
      // Build our app and trigger an initial frame.
      await tester.pumpWidget(const ArunivoApp());

      // Verify splash screen displays brand tagline and location.
      expect(find.text('Healthcare Connected'), findsOneWidget);
      expect(find.text('Bangladesh'), findsOneWidget);

      // Advance through the splash animation and initialization duration.
      await tester.pump(const Duration(milliseconds: 3500));
      await tester.pumpAndSettle();

      // Verify transition to AuthScreen completes
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsWidgets);

      // Sign in to reach MainShell
      final signInButton = find.byKey(const Key('auth_sign_in_submit_button'));
      await tester.ensureVisible(signInButton);
      await tester.tap(signInButton);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // Verify transition to MainShell completes successfully with 4 approved destinations
      expect(find.text('Care starts with a connection.'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Doctors'), findsOneWidget);
      expect(find.text('Blood'), findsOneWidget);
      expect(find.text('Community'), findsOneWidget);
    },
  );
}
