import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arunivo_app/app/main_shell.dart';
import 'package:arunivo_app/app/widgets/arunivo_bottom_nav_bar.dart';

void main() {
  testWidgets('ArunivoBottomNavBar renders and settles cleanly', (
    WidgetTester tester,
  ) async {
    int selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: ArunivoBottomNavBar(
            currentIndex: selected,
            onTap: (idx) => selected = idx,
            items: const [
              ArunivoNavItem(
                icon: Icons.home,
                activeIcon: Icons.home,
                label: 'Home',
              ),
              ArunivoNavItem(
                icon: Icons.search,
                activeIcon: Icons.search,
                label: 'Search',
              ),
              ArunivoNavItem(
                icon: Icons.person,
                activeIcon: Icons.person,
                label: 'Person',
              ),
              ArunivoNavItem(
                icon: Icons.settings,
                activeIcon: Icons.settings,
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(selected, 1);
  });

  testWidgets('MainShell renders and settles cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.pumpAndSettle();
    expect(find.text('Care starts with a connection.'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
