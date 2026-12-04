import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rideline/screens/reports_screen.dart';
import 'package:rideline/services/app_state.dart';
import 'package:rideline/theme/app_theme.dart';

/// FR-05: the Reports page shows the monthly ridership report.
void main() {
  Future<void> pumpReports(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        // Wednesday: 15 service days so far this month, 13 riders a day.
        create: (_) => AppState(today: DateTime(2026, 10, 21)),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ReportsScreen()),
        ),
      ),
    );
  }

  testWidgets('shows the current month with a table per route on a laptop', (tester) async {
    await pumpReports(tester, const Size(1400, 1000));

    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('195'), findsWidgets); // Rides card + "All routes" row
    expect(find.text('ROUTE'), findsOneWidget);
    expect(find.text('Chilonzor → Tashkent City Office'), findsOneWidget);
    expect(find.text('Rides by department'), findsOneWidget);
  });

  testWidgets('can go back one month but not into the future', (tester) async {
    await pumpReports(tester, const Size(1400, 1000));

    final next = tester.widget<IconButton>(find.byKey(const Key('report_next_month')));
    expect(next.onPressed, isNull);

    await tester.tap(find.byKey(const Key('report_previous_month')));
    await tester.pump();

    expect(find.text('September 2026'), findsOneWidget);
    expect(find.text('No rides in September 2026'), findsOneWidget);
    // Routes started in September, so there is nothing further back.
    final previous = tester.widget<IconButton>(find.byKey(const Key('report_previous_month')));
    expect(previous.onPressed, isNull);
  });

  testWidgets('fits on a phone, with a list instead of the table', (tester) async {
    await pumpReports(tester, const Size(390, 844));

    expect(tester.takeException(), isNull);
    expect(find.text('ROUTE'), findsNothing);
    expect(find.text('Chilonzor → Tashkent City Office'), findsOneWidget);
  });
}
