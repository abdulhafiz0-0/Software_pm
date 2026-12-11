import 'package:flutter_test/flutter_test.dart';
import 'package:rideline/models/shuttle_route.dart';
import 'package:rideline/screens/routes_screen.dart';
import 'package:rideline/services/app_state.dart';

/// FR-01: the Routes screen can show only the routes that run on one date.
void main() {
  ShuttleRoute route(String id, Set<int> weekdays, DateTime start, DateTime end) => ShuttleRoute(
        id: id,
        name: 'Route $id',
        stops: const [],
        weekdays: weekdays,
        startDate: start,
        endDate: end,
        capacity: 10,
        pricePerSeat: 10000,
      );

  final weekdayRoute = route('a', {1, 2, 3, 4, 5}, DateTime(2026, 10, 1), DateTime(2026, 12, 31));
  final saturdayRoute = route('b', {6}, DateTime(2026, 10, 1), DateTime(2026, 12, 31));
  final novemberRoute = route('c', {1, 2, 3, 4, 5}, DateTime(2026, 11, 1), DateTime(2026, 11, 30));
  final all = [weekdayRoute, saturdayRoute, novemberRoute];

  test('a weekday keeps only the routes that run that weekday', () {
    final result = routesRunningOn(all, DateTime(2026, 10, 21)); // Wednesday
    expect(result.map((r) => r.id), ['a']);
  });

  test('a Saturday shows only the Saturday route', () {
    final result = routesRunningOn(all, DateTime(2026, 10, 24));
    expect(result.map((r) => r.id), ['b']);
  });

  test('routes outside their date range are left out', () {
    expect(routesRunningOn(all, DateTime(2026, 11, 4)).map((r) => r.id), ['a', 'c']); // Wed in Nov
    expect(routesRunningOn(all, DateTime(2027, 1, 6)), isEmpty); // after every end date
  });

  test('the first and last day of a route are included', () {
    expect(routesRunningOn([novemberRoute], DateTime(2026, 11, 30)), hasLength(1)); // Monday
    expect(routesRunningOn([weekdayRoute], DateTime(2026, 10, 1)), hasLength(1)); // Thursday
  });

  test('the time of day does not matter', () {
    expect(routesRunningOn(all, DateTime(2026, 10, 21, 23, 59)).map((r) => r.id), ['a']);
  });

  test('a Sunday shows no sample routes', () {
    final state = AppState(today: DateTime(2026, 10, 21));
    expect(routesRunningOn(state.routes, DateTime(2026, 10, 25)), isEmpty);
    expect(routesRunningOn(state.routes, DateTime(2026, 10, 21)), hasLength(state.routes.length));
  });
}
