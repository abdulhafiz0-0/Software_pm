import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_grid.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_pill.dart';

/// Monthly ridership report (FR-05): rides, riders and seat use per route
/// for one calendar month, counted from seat bookings.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  /// First day of the month on screen. Null means the current month.
  DateTime? _month;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final current = DateTime(state.today.year, state.today.month, 1);
    final month = _month ?? current;
    final report = state.ridershipReport(month);

    void showMonth(int offset) => setState(() => _month = DateTime(month.year, month.month + offset, 1));

    return PageBody(
      children: [
        const PageHeader(
          title: 'Ridership report',
          subtitle: 'Rides, riders and seat use per route for one month, counted from seat bookings.',
          requirementIds: ['FR-05'],
        ),
        _MonthPicker(
          report: report,
          onPrevious: month.isAfter(state.firstReportMonth) ? () => showMonth(-1) : null,
          onNext: month.isBefore(current) ? () => showMonth(1) : null,
        ),
        const SizedBox(height: 18),
        if (report.isEmpty)
          AppCard(
            child: EmptyState(
              icon: Icons.bar_chart_outlined,
              title: 'No rides in ${Fmt.monthYear(month)}',
              message: 'Seats booked for this month will show up here.',
            ),
          )
        else ...[
          _Totals(report: report),
          const SizedBox(height: 18),
          _DailyChart(report: report),
          const SizedBox(height: 18),
          _RouteTable(report: report),
          const SizedBox(height: 18),
          _DepartmentBreakdown(report: report),
        ],
        const SizedBox(height: 12),
        const Text(
          'Final version: sent to the organizer by email on the 1st of each month, '
          "with rides taken from the driver's boarding list instead of bookings.",
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

/// Green when a route is well used, amber when most seats stay empty.
PillTone _occupancyTone(double occupancy) {
  if (occupancy >= 0.8) return PillTone.ok;
  if (occupancy >= 0.5) return PillTone.info;
  return PillTone.warning;
}

Color _occupancyColor(double occupancy) {
  switch (_occupancyTone(occupancy)) {
    case PillTone.ok:
      return AppColors.accent;
    case PillTone.warning:
      return AppColors.warning;
    default:
      return AppColors.primary;
  }
}

class _MonthPicker extends StatelessWidget {
  final RidershipReport report;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const _MonthPicker({required this.report, required this.onPrevious, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final period = '${Fmt.date(report.periodStart)} – ${Fmt.date(report.periodEnd)}';

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          IconButton(
            key: const Key('report_previous_month'),
            tooltip: 'Previous month',
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrevious,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  Fmt.monthYear(report.month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  report.isMonthToDate ? 'Month to date · $period' : period,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('report_next_month'),
            tooltip: 'Next month',
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  final RidershipReport report;
  const _Totals({required this.report});

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      children: [
        StatCard(
          label: 'Rides',
          value: '${report.rides}',
          icon: Icons.directions_bus_outlined,
          hint: '${report.ridesPerDay.toStringAsFixed(1)} per service day',
        ),
        StatCard(
          label: 'Riders',
          value: '${report.riders}',
          icon: Icons.people_outline,
          color: AppColors.accent,
          hint: 'different employees',
        ),
        StatCard(
          label: 'Seat occupancy',
          value: Fmt.percent(report.occupancy),
          icon: Icons.event_seat_outlined,
          color: _occupancyColor(report.occupancy),
          hint: '${report.rides} of ${report.seatsOffered} seats',
        ),
        StatCard(
          label: 'Cancelled',
          value: '${report.cancellations}',
          icon: Icons.cancel_outlined,
          color: report.cancellations == 0 ? AppColors.textMuted : AppColors.danger,
          hint: '${Fmt.percent(report.cancellationRate)} of bookings',
        ),
      ],
    );
  }
}

class _DailyChart extends StatelessWidget {
  final RidershipReport report;
  const _DailyChart({required this.report});

  static const double _maxBarHeight = 120;
  static const double _maxBarSlot = 36;

  @override
  Widget build(BuildContext context) {
    final busiest = report.busiestDay;
    final most = busiest?.rides ?? 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Rides per service day', style: TextStyle(fontWeight: FontWeight.w800)),
              if (busiest != null)
                Text(
                  'Busiest: ${Fmt.shortDate(busiest.date)} · ${busiest.rides} rides',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: _maxBarHeight + 24,
            child: LayoutBuilder(
              builder: (context, c) {
                // Thin bars early in the month, never wider than _maxBarSlot.
                final slot = report.days.isEmpty
                    ? 0.0
                    : math.min(_maxBarSlot, (c.maxWidth / report.days.length).floorToDouble());
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final day in report.days)
                      SizedBox(
                        width: slot,
                        child: _bar(day, most),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(DailyRides day, int most) {
    return Tooltip(
      message: '${Fmt.shortDate(day.date)} · ${day.rides} rides',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              height: most == 0 ? 0 : _maxBarHeight * day.rides / most,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 14,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.date.day}',
                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteTable extends StatelessWidget {
  final RidershipReport report;
  const _RouteTable({required this.report});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('By route', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 640 ? _wideTable() : _narrowList(),
          ),
        ],
      ),
    );
  }

  Widget _wideTable() {
    const head = TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 12);

    Widget row(List<Widget> cells, {bool header = false, bool total = false}) {
      const flex = [5, 2, 2, 2, 3, 2];
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: header ? AppColors.background : null,
          border: header ? null : const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(fontWeight: total ? FontWeight.w800 : null),
          child: Row(
            children: [
              for (var i = 0; i < cells.length; i++)
                Expanded(
                  flex: flex[i],
                  child: Align(alignment: i == 0 ? Alignment.centerLeft : Alignment.centerRight, child: cells[i]),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        row(header: true, const [
          Text('ROUTE', style: head),
          Text('DAYS', style: head),
          Text('RIDES', style: head),
          Text('RIDERS', style: head),
          Text('OCCUPANCY', style: head),
          Text('CANCELLED', style: head),
        ]),
        for (final r in report.routes)
          row([
            Text(r.routeName),
            Text('${r.serviceDays}'),
            Text('${r.rides}'),
            Text('${r.riders}'),
            StatusPill(Fmt.percent(r.occupancy), tone: _occupancyTone(r.occupancy)),
            Text('${r.cancellations}'),
          ]),
        row(total: true, [
          const Text('All routes'),
          Text('${report.days.length}'),
          Text('${report.rides}'),
          Text('${report.riders}'),
          StatusPill(Fmt.percent(report.occupancy), tone: _occupancyTone(report.occupancy)),
          Text('${report.cancellations}'),
        ]),
      ],
    );
  }

  Widget _narrowList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in report.routes)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(r.routeName, style: const TextStyle(fontWeight: FontWeight.w700))),
                    const SizedBox(width: 8),
                    StatusPill(Fmt.percent(r.occupancy), tone: _occupancyTone(r.occupancy)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${r.rides} rides · ${r.riders} riders · ${r.serviceDays} days · ${r.cancellations} cancelled',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DepartmentBreakdown extends StatelessWidget {
  final RidershipReport report;
  const _DepartmentBreakdown({required this.report});

  @override
  Widget build(BuildContext context) {
    final most = report.departments.isEmpty ? 0 : report.departments.first.rides;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rides by department', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          for (final d in report.departments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(width: 110, child: Text(d.department, overflow: TextOverflow.ellipsis)),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: most == 0 ? 0 : d.rides / most,
                        minHeight: 10,
                        color: AppColors.accent,
                        backgroundColor: AppColors.background,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 90,
                    child: Text(
                      '${d.rides} · ${Fmt.percent(report.rides == 0 ? 0 : d.rides / report.rides)}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
