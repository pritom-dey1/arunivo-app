import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/app/main_shell.dart';
import 'package:arunivo_app/core/theme/app_theme.dart';
import 'package:arunivo_app/features/doctors/presentation/screens/doctor_listing_screen.dart';

void main() {
  group('Arunivo Page Transitions Tests', () {
    test('1. AppTheme defines CupertinoPageTransitionsBuilder across all platforms', () {
      final theme = AppTheme.lightTheme;
      final builders = theme.pageTransitionsTheme.builders;

      expect(
        builders[TargetPlatform.android],
        isA<CupertinoPageTransitionsBuilder>(),
      );
      expect(
        builders[TargetPlatform.iOS],
        isA<CupertinoPageTransitionsBuilder>(),
      );
      expect(
        builders[TargetPlatform.linux],
        isA<CupertinoPageTransitionsBuilder>(),
      );
      expect(
        builders[TargetPlatform.macOS],
        isA<CupertinoPageTransitionsBuilder>(),
      );
      expect(
        builders[TargetPlatform.windows],
        isA<CupertinoPageTransitionsBuilder>(),
      );
      expect(
        builders[TargetPlatform.fuchsia],
        isA<CupertinoPageTransitionsBuilder>(),
      );
    });

    testWidgets(
      '2. MainShell bottom tab switching animates directional slide and settles',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const MainShell()),
        );
        await tester.pumpAndSettle();

        // Initially on Home (index 0)
        expect(find.text('Care starts with a connection.'), findsOneWidget);

        // Tap 'Doctors' tab (forward transition from index 0 -> 1)
        await tester.tap(find.text('Doctors'));

        // Advance one frame into the transition to observe active transitions
        await tester.pump(const Duration(milliseconds: 100));

        // Verify FadeTransition and SlideTransition are active in the tree
        expect(find.byType(FadeTransition), findsWidgets);
        expect(find.byType(SlideTransition), findsWidgets);

        // Complete transition animation
        await tester.pumpAndSettle();

        // Verify Doctors screen is fully settled
        expect(find.byType(DoctorListingScreen), findsOneWidget);

        // Tap 'Home' tab (backward transition from index 1 -> 0)
        await tester.tap(find.text('Home'));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(FadeTransition), findsWidgets);
        expect(find.byType(SlideTransition), findsWidgets);

        await tester.pumpAndSettle();
        expect(find.text('Care starts with a connection.'), findsOneWidget);
      },
    );

    testWidgets(
      '3. MaterialPageRoute navigation uses page transitions and settles cleanly',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) =>
                            const Scaffold(body: Text('Destination Screen')),
                      ),
                    );
                  },
                  child: const Text('Go to Destination'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Go to Destination'));
        await tester.pump(const Duration(milliseconds: 100));

        // Destination is transitioning in
        await tester.pumpAndSettle();
        expect(find.text('Destination Screen'), findsOneWidget);
      },
    );
  });
}
