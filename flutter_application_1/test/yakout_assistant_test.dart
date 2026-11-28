import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/screens/customer_home_screen.dart';

void main() {
  testWidgets(
    'Yakout launcher opens above customer tabs and preserves return state',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.linux),
          home: const CustomerHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationDestination), findsNWidgets(4));
      const destinations = ['Home', 'Favorites', 'Profile'];
      for (final destination in destinations) {
        if (destination != 'Home') {
          await tester.tap(find.text(destination));
          await tester.pumpAndSettle();
        }
        expect(find.byTooltip('Chat with Yakout'), findsOneWidget);

        await tester.tap(find.byTooltip('Chat with Yakout'));
        await tester.pumpAndSettle();
        expect(find.text('Yakout'), findsOneWidget);
        expect(
          find.text('Yakout chat is available on Android and iOS.'),
          findsOneWidget,
        );

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byTooltip('Chat with Yakout'), findsOneWidget);
      }
      expect(find.text('My Account'), findsOneWidget);
    },
  );
}
