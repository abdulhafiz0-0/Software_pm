import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rideline/screens/bookings_screen.dart';
import 'package:rideline/services/app_state.dart';
import 'package:rideline/services/nav_controller.dart';

void main() {
  testWidgets('search filters the passenger list by name', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState(today: DateTime(2026, 10, 21))),
          ChangeNotifierProvider(create: (_) => NavController()),
        ],
        child: const MaterialApp(home: Scaffold(body: BookingsScreen())),
      ),
    );

    final cancel = find.byTooltip('Cancel seat');
    expect(cancel, findsWidgets); // the sample data has passengers to filter

    await tester.enterText(find.byKey(const Key('booking_search')), 'zzzz');
    await tester.pump();
    expect(cancel, findsNothing);
    expect(find.text('No match'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('booking_search')), '');
    await tester.pump();
    expect(cancel, findsWidgets);
  });
}
