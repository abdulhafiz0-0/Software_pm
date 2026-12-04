/// Ridership on one route for the report period (FR-05).
class RouteRidership {
  final String routeId;
  final String routeName;

  /// Days in the period on which the route ran.
  final int serviceDays;

  /// Seats the route could have filled: capacity × service days.
  final int seatsOffered;

  /// Active bookings in the period. Each one counts as a ride.
  final int rides;

  /// Bookings in the period that were cancelled.
  final int cancellations;

  /// Number of different employees who rode at least once.
  final int riders;

  const RouteRidership({
    required this.routeId,
    required this.routeName,
    required this.serviceDays,
    required this.seatsOffered,
    required this.rides,
    required this.cancellations,
    required this.riders,
  });

  /// Share of offered seats that were used, 0.0 – 1.0.
  double get occupancy => seatsOffered == 0 ? 0 : rides / seatsOffered;

  /// Average rides per day the route ran.
  double get ridesPerDay => serviceDays == 0 ? 0 : rides / serviceDays;
}

/// Rides on one calendar day, across all routes.
class DailyRides {
  final DateTime date;
  final int rides;
  const DailyRides(this.date, this.rides);
}

/// Rides taken by the employees of one department.
class DepartmentRides {
  final String department;
  final int rides;
  const DepartmentRides(this.department, this.rides);
}

/// Monthly ridership report (FR-05).
///
/// Covers one calendar month. For the current month the period stops at
/// today, so seats booked for the coming days are not counted yet.
class RidershipReport {
  /// First day of the reported month.
  final DateTime month;
  final DateTime periodStart;
  final DateTime periodEnd;

  /// One line per route that ran or had bookings, most rides first.
  final List<RouteRidership> routes;

  /// Every day in the period on which at least one route ran, in date order.
  final List<DailyRides> days;

  /// Rides per department, most rides first.
  final List<DepartmentRides> departments;

  /// Number of different employees who rode at least once, on any route.
  final int riders;

  const RidershipReport({
    required this.month,
    required this.periodStart,
    required this.periodEnd,
    required this.routes,
    required this.days,
    required this.departments,
    required this.riders,
  });

  int get rides => routes.fold(0, (sum, r) => sum + r.rides);
  int get cancellations => routes.fold(0, (sum, r) => sum + r.cancellations);
  int get seatsOffered => routes.fold(0, (sum, r) => sum + r.seatsOffered);

  /// Share of offered seats that were used, across all routes.
  double get occupancy => seatsOffered == 0 ? 0 : rides / seatsOffered;

  /// Share of the period's bookings that were cancelled.
  double get cancellationRate {
    final booked = rides + cancellations;
    return booked == 0 ? 0 : cancellations / booked;
  }

  /// Average rides per service day, across all routes.
  double get ridesPerDay => days.isEmpty ? 0 : rides / days.length;

  /// Day with the most rides, or null if nobody rode.
  DailyRides? get busiestDay {
    DailyRides? best;
    for (final d in days) {
      if (d.rides > 0 && (best == null || d.rides > best.rides)) best = d;
    }
    return best;
  }

  /// True while the month is still running (the period ends before its last day).
  bool get isMonthToDate => periodEnd.isBefore(DateTime(month.year, month.month + 1, 0));

  /// Nothing was booked for the period.
  bool get isEmpty => rides == 0 && cancellations == 0;
}
