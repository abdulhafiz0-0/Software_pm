import '../models/models.dart';

/// Builds the monthly ridership report (FR-05) from seat bookings.
///
/// A ride is an active booking on a day the route runs. The prototype has no
/// boarding check-in yet, so every booked seat counts as a ride. The final
/// version will count riders from the driver's boarding list instead.
class RidershipReportService {
  RidershipReportService._();

  /// Report for the calendar month that contains [month].
  ///
  /// Days after [today] are left out, so the current month shows
  /// "month to date" and seats booked for the coming days are not counted.
  /// Cancelled bookings are counted separately and never as rides.
  static RidershipReport build({
    required DateTime month,
    required DateTime today,
    required List<ShuttleRoute> routes,
    required List<Booking> bookings,
    required List<Employee> employees,
  }) {
    final start = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    final todayDate = DateTime(today.year, today.month, today.day);
    final end = monthEnd.isAfter(todayDate) ? todayDate : monthEnd;

    // Every calendar day in the period (empty if the month is in the future).
    final periodDays = <DateTime>[
      for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) d,
    ];

    bool inPeriod(DateTime date) {
      final d = DateTime(date.year, date.month, date.day);
      return !d.isBefore(start) && !d.isAfter(end);
    }

    final routeIds = {for (final r in routes) r.id};
    final periodBookings = bookings.where((b) => routeIds.contains(b.routeId) && inPeriod(b.date)).toList();
    final rides = periodBookings.where((b) => b.isActive).toList();

    // ---------------------------------------------------------- per route
    final lines = <RouteRidership>[];
    for (final route in routes) {
      final serviceDays = periodDays.where(route.runsOn).length;
      final routeRides = rides.where((b) => b.routeId == route.id).toList();
      final cancelled = periodBookings.where((b) => b.routeId == route.id && !b.isActive).length;

      // Skip routes that did not run this month and had nothing booked.
      if (serviceDays == 0 && routeRides.isEmpty && cancelled == 0) continue;

      lines.add(RouteRidership(
        routeId: route.id,
        routeName: route.name,
        serviceDays: serviceDays,
        seatsOffered: route.capacity * serviceDays,
        rides: routeRides.length,
        cancellations: cancelled,
        riders: routeRides.map((b) => b.employeeId).toSet().length,
      ));
    }
    lines.sort((a, b) {
      final byRides = b.rides.compareTo(a.rides);
      return byRides != 0 ? byRides : a.routeName.compareTo(b.routeName);
    });

    // ------------------------------------------------------------ per day
    final ridesOnDay = <DateTime, int>{};
    for (final b in rides) {
      final d = DateTime(b.date.year, b.date.month, b.date.day);
      ridesOnDay[d] = (ridesOnDay[d] ?? 0) + 1;
    }
    final days = [
      for (final d in periodDays)
        if (ridesOnDay.containsKey(d) || routes.any((r) => r.runsOn(d))) DailyRides(d, ridesOnDay[d] ?? 0),
    ];

    // ----------------------------------------------------- per department
    final departmentOf = {for (final e in employees) e.id: e.department};
    final ridesByDepartment = <String, int>{};
    for (final b in rides) {
      final dept = departmentOf[b.employeeId] ?? 'Other';
      ridesByDepartment[dept] = (ridesByDepartment[dept] ?? 0) + 1;
    }
    final departments = [
      for (final e in ridesByDepartment.entries) DepartmentRides(e.key, e.value),
    ]..sort((a, b) {
        final byRides = b.rides.compareTo(a.rides);
        return byRides != 0 ? byRides : a.department.compareTo(b.department);
      });

    return RidershipReport(
      month: start,
      periodStart: start,
      periodEnd: end,
      routes: lines,
      days: days,
      departments: departments,
      riders: rides.map((b) => b.employeeId).toSet().length,
    );
  }
}
