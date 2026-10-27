import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/main.dart';

void main() {
  testWidgets('Arunivo app smoke test - launches home and navigation shell', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ArunivoApp());

    // Verify key brand elements and discovery prompts are rendered.
    expect(find.text('Find verified doctors in Chattogram'), findsOneWidget);
    expect(find.text('Doctors'), findsOneWidget);
    expect(find.text('Appointments'), findsOneWidget);
    expect(find.text('Emergency Blood Support'), findsOneWidget);
  });
}
