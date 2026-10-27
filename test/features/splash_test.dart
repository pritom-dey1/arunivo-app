import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/splash/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen renders branding and navigates gracefully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(
          minDisplayDuration: Duration(milliseconds: 300),
        ),
      ),
    );

    // Initial render
    expect(find.text('Healthcare Connected'), findsOneWidget);
    expect(find.text('Chattogram, Bangladesh'), findsOneWidget);
    expect(find.text('Version 1.0.0 (Early MVP)'), findsOneWidget);

    // Advance time beyond the test duration (300ms + buffer)
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // Verify it transitioned to the home screen
    expect(find.text('Find verified doctors in Chattogram'), findsOneWidget);
  });
}
