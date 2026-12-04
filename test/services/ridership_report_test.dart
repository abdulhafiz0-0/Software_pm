import 'package:flutter_test/flutter_test.dart';
import 'package:rideline/models/models.dart';
import 'package:rideline/services/app_state.dart';
import 'package:rideline/services/ridership_report_service.dart';

/// FR-05: monthly ridership report built from seat bookings.
void main() {
  // October 2026: the 1st is a Thursday, so Oct 1–15 has 11 weekdays.
  final route = ShuttleRoute(
    id: 'r',
    name: 'Test route',
    stops: const [
      Stop(id: 's1', name: 'A', time: '08:00', lat: 41.3, lng: 69.2),
      Stop(id: 's2', name: 'B', time: '08:20', lat: 41.31, lng: 69.25),
    ],
    weekdays: const {1, 2, 3, 4, 5},
    startDate: DateTime(2026, 10, 1),
    endDate: DateTime(2026, 12, 31),
    capacity: 4,
    pricePerSeat: 10000,
  );

  const employees = [
    Employee(id: 'e1', name: 'A One', department: 'IT', phone: '', email: ''),
    Employee(id: 'e2', name: 'B Two', department: 'HR', phone: '', email: ''),
    Employee(id: 'e3', name: 'C Three', department: 'IT', phone: '', email: ''),
  ];

  var nextId = 1;
  Booking b(String employeeId, DateTime date, {bool cancelled = false}) => Booking(
        id: 'b${nextId++}',
        routeId: 'r',
        employeeId: employeeId,
        stopId: 's1',
        seatNumber: 1,
        date: date,
        status: cancelled ? BookingStatus.cancelled : BookingStatus.active,
        createdAt: DateTime(2026, 9, 30),
      );

  RidershipReport build(List<Booking> bookings, {required DateTime today, DateTime? month}) =>
      RidershipReportService.build(
        month: month ?? today,
        today: today,
        routes: [route],
        bookings: bookings,
        employees: employees,
      );

  test('counts active bookings as rides and cancellations separately', () {
    final report = build(
      [
        b('e1', DateTime(2026, 10, 5)),
        b('e2', DateTime(2026, 10, 5)),
        b('e1', DateTime(2026, 10, 6)),
        b('e3', DateTime(2026, 10, 6), cancelled: true),
      ],
      today: DateTime(2026, 10, 31),
    );

    expect(report.rides, 3);
    expect(report.cancellations, 1);
    expect(report.riders, 2); // e1 rode twice, e3 only cancelled
    expect(report.cancellationRate, 0.25);
  });

  test('leaves out bookings from other months', () {
    final report = build(
      [
        b('e1', DateTime(2026, 10, 30)),
        b('e1', DateTime(2026, 11, 2)),
      ],
      today: DateTime(2026, 11, 30),
      month: DateTime(2026, 10, 1),
    );

    expect(report.rides, 1);
    expect(report.isMonthToDate, isFalse);
    expect(report.periodEnd, DateTime(2026, 10, 31));
  });

  test('current month stops at today, so seats booked for later are not rides yet', () {
    final report = build(
      [
        b('e1', DateTime(2026, 10, 14)),
        b('e1', DateTime(2026, 10, 15)),
        b('e1', DateTime(2026, 10, 16)), // tomorrow
      ],
      today: DateTime(2026, 10, 15),
    );

    expect(report.rides, 2);
    expect(report.isMonthToDate, isTrue);
    expect(report.periodStart, DateTime(2026, 10, 1));
    expect(report.periodEnd, DateTime(2026, 10, 15));
  });

  test('occupancy = rides / (capacity × service days)', () {
    final report = build(
      [
        for (var day = 1; day <= 15; day++)
          if (route.runsOn(DateTime(2026, 10, day))) b('e1', DateTime(2026, 10, day)),
      ],
      today: DateTime(2026, 10, 15),
    );

    final line = report.routes.single;
    expect(line.serviceDays, 11); // weekdays from Thu 1 Oct to Thu 15 Oct
    expect(line.seatsOffered, 44); // 4 seats × 11 days
    expect(line.rides, 11);
    expect(line.occupancy, 0.25);
    expect(report.days.length, 11); // weekends are not service days
    expect(report.ridesPerDay, 1.0);
  });

  test('ranks departments by rides', () {
    final day = DateTime(2026, 10, 5);
    final report = build(
      [b('e1', day), b('e2', day), b('e3', day), b('e3', DateTime(2026, 10, 6))],
      today: DateTime(2026, 10, 31),
    );

    expect(report.departments.map((d) => d.department).toList(), ['IT', 'HR']);
    expect(report.departments.first.rides, 3);
    expect(report.busiestDay?.date, day);
  });

  test('a month with no bookings gives an empty report', () {
    final report = build([], today: DateTime(2026, 10, 31));

    expect(report.isEmpty, isTrue);
    expect(report.busiestDay, isNull);
    expect(report.occupancy, 0);
  });

  group('AppState with seed data', () {
    // Wednesday 21 Oct 2026: 15 weekdays from 1 to 21 Oct, 13 regular riders a day.
    final state = AppState(today: DateTime(2026, 10, 21));

    test('report for the current month counts seeded bookings up to today', () {
      final report = state.ridershipReport(DateTime(2026, 10, 1));

      expect(report.rides, 15 * 13);
      expect(report.riders, 13);
      expect(report.seatsOffered, 15 * (12 + 14 + 10));
      expect(report.routes.length, 3);
      expect(report.routes.first.routeId, 'r1'); // 6 riders a day, the most
    });

    test('the month picker starts at the month the routes started', () {
      expect(state.firstReportMonth, DateTime(2026, 9, 1));
      expect(state.ridershipReport(DateTime(2026, 9, 1)).isEmpty, isTrue);
    });
  });
}
