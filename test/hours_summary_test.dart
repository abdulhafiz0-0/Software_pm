import 'package:flutter_test/flutter_test.dart';
import 'package:rideline/models/driver.dart';
import 'package:rideline/models/hours_entry.dart';
import 'package:rideline/screens/hours_screen.dart';
import 'package:rideline/services/app_state.dart';

/// FR-07 / NFR-03: weekly hours summary per driver on the Driver hours screen.
void main() {
  final monday = DateTime(2026, 10, 19);

  Driver driver(String id, String name) => Driver(
        id: id,
        name: name,
        phone: '',
        licenseNumber: '',
        licenseExpiresOn: DateTime(2027, 1, 1),
        vehicle: '',
      );

  HoursEntry e(String driverId, int dayOffset, double worked) => HoursEntry(
        driverId: driverId,
        date: DateTime(2026, 10, 19 + dayOffset),
        hoursWorked: worked,
        restHours: 14,
      );

  final ali = driver('a', 'Ali');
  final bek = driver('b', 'Bek');

  test('totals, worked days and average for one week', () {
    final entries = [e('a', 0, 8), e('a', 1, 7), e('a', 2, 9)];
    final s = DriverWeekSummary.of(entries, ali, monday);
    expect(s.totalHours, 24);
    expect(s.daysWorked, 3);
    expect(s.averagePerDay, 8);
    expect(s.hoursLeft, 16);
    expect(s.isOverLimit, isFalse);
    expect(s.isNearLimit, isFalse);
  });

  test('entries from other drivers and other weeks are ignored', () {
    final entries = [
      e('a', 0, 8),
      e('b', 0, 10), // other driver
      e('a', -1, 9), // previous Sunday
      e('a', 7, 9), // next Monday
      e('a', 6, 4), // this Sunday counts
    ];
    final s = DriverWeekSummary.of(entries, ali, monday);
    expect(s.totalHours, 12);
    expect(s.daysWorked, 2);
  });

  test('days with 0 hours are not counted as worked', () {
    final s = DriverWeekSummary.of([e('a', 0, 8), e('a', 1, 0)], ali, monday);
    expect(s.daysWorked, 1);
    expect(s.averagePerDay, 8);
  });

  test('a driver with no hours has zero totals', () {
    final s = DriverWeekSummary.of(const [], ali, monday);
    expect(s.totalHours, 0);
    expect(s.daysWorked, 0);
    expect(s.averagePerDay, 0);
  });

  test('over and near the weekly limit', () {
    final over = DriverWeekSummary.of([for (var i = 0; i < 5; i++) e('a', i, 9)], ali, monday); // 45 h
    expect(over.isOverLimit, isTrue);
    expect(over.hoursLeft, -5);
    expect(over.limitShare, greaterThan(1));

    final near = DriverWeekSummary.of([for (var i = 0; i < 4; i++) e('a', i, 9)], ali, monday); // 36 h
    expect(near.isOverLimit, isFalse);
    expect(near.isNearLimit, isTrue);
  });

  test('summaries are sorted by hours, then by name', () {
    final cem = driver('c', 'Cem');
    final entries = [e('a', 0, 6), e('b', 0, 9), e('c', 0, 6)];
    final result = weeklySummaries(entries, [cem, ali, bek], monday);
    expect(result.map((s) => s.driver.name), ['Bek', 'Ali', 'Cem']);
  });

  test('sample data: the overloaded driver is listed first', () {
    final state = AppState(today: DateTime(2026, 10, 21)); // Wednesday
    final result = weeklySummaries(state.hours, state.drivers, monday);
    expect(result, hasLength(state.drivers.length));
    expect(result.first.driver.id, 'd1');
    expect(result.first.totalHours, 29.5); // 11.5 + 9 + 9 (Mon–Wed)
  });
}
