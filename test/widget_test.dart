import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/main.dart';

void main() {
  testWidgets(
    'Arunivo app smoke test - launches splash and transitions to home',
    (WidgetTester tester) async {
      // Build our app and trigger an initial frame.
      await tester.pumpWidget(const ArunivoApp());

      // Verify splash screen displays brand tagline and location.
      expect(find.text('Healthcare Connected'), findsOneWidget);
      expect(find.text('Chattogram, Bangladesh'), findsOneWidget);

      // Advance through the splash animation and initialization duration.
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      // Verify transition to MainShell completes successfully.
      expect(find.text('Find verified doctors in Chattogram'), findsOneWidget);
      expect(find.text('Doctors'), findsOneWidget);
      expect(find.text('Appointments'), findsOneWidget);
      expect(find.text('Emergency Blood Support'), findsOneWidget);
    },
  );
}
