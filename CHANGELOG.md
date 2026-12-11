# Changelog

All notable changes to RideLine are recorded here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and version numbers
match `version:` in `pubspec.yaml`. Record pending changes under **Unreleased**. Keep that heading
at the top even when it is empty: when publishing, add a new version heading with the date below it
and move the entries there. Name the requirement IDs (FR-xx, NFR-xx) or Jira key (RL-xx) where they
apply.

## [Unreleased]

## [0.8.0] - 2026-12-11

### Added
- **Weekly summary** on Driver hours: the team's total for the selected week, then one card per
  driver (most hours first) with the week total against the 40 h limit, days worked, average
  hours per day and hours left. Cards turn amber near the limit and red over it (FR-07, NFR-03, KAN-43).

## [0.7.0] - 2026-12-11

### Added
- **Employees** page: HR can add, edit, search and delete employees. Deleting frees the person's
  seats from today on; past bookings and reports keep their name (FR-02, FR-03).

## [0.6.0] - 2026-12-11

### Added
- **Filter by date** on Routes: pick a day to list only the routes that run then (inside the
  route's dates and on one of its weekdays), with the number of matching routes. Clear the filter
  from the date chip or **Show all routes** (FR-01, KAN-42).

## [0.5.1] - 2026-12-04

### Added
- `.gitignore` for Flutter tooling, build output, test coverage, logs, secrets, editor and OS
  files. `pubspec.lock` stays tracked so everyone uses the same dependency versions (KAN-41).

### Removed
- Generated files that were committed by mistake are no longer tracked: `build/`, `.dart_tool/`
  and `.flutter-plugins-dependencies`. They stay on disk; run `flutter pub get` after pulling.

## [0.5.0] - 2026-12-04

### Added
- Retain and restore each shuttle's last known location for up to five minutes, and indicate when
  the location is no longer available (NFR-02).
- CI/CD workflow (`.github/workflows/ci-cd.yml`): `flutter analyze` and `flutter test` on every
  pull request and push to main, then the web app is deployed to GitHub Pages from main.

### Fixed
- The app did not compile after driver license expiry dates were added: the sample driver-hours
  data still used the old `MockData.drivers` list.
- Side-menu labels and the RideLine logo no longer overflow the 240 px menu, which failed the
  dashboard widget test on Flutter 3.50.
- Removed duplicate imports in the invoices and tracking screens (analyzer warnings).

## [0.4.0] - 2026-12-04

### Added
- Monthly ridership report on a new **Reports** page (FR-05): rides, riders, seat occupancy and
  cancellations for one month, with a line per route, rides per service day and rides by
  department. Counted from seat bookings up to today; a month picker goes back to when the
  first route started.

## [0.3.0] - 2026-12-04

### Added
- Search box on Seat booking that filters the passenger list by employee name (FR-02).

## [0.2.0] - 2026-12-04

Post-midterm fixes and repository tooling.

### Added
- `CHANGELOG.md` (this file).
- Pull request template with the `[RL-123] type(scope): summary` title format, a risk map and a
  review checklist (`.github/pull_request_template.md`), plus an alternate template in
  `.github/PULL_REQUEST_TEMPLATE/PULL_REQUEST_CP_TEMPLATE.md`.
- `CODEOWNERS` rules that request reviews from the owner of each area (design, testing, backend,
  frontend) and from project management for everything else.
- Issue templates for bug reports and feature requests (#19).

### Fixed
- Live tracking no longer sends a false arrival notification for the route's starting point at the
  beginning of every simulation. Notifications now start from the first real stop and always use
  the simulator's ETA (FR-08).
- `flutter test` failed because `test/widget_test.dart` was empty. The login/dashboard smoke test
  is restored.

## [0.1.0] - 2026-10-29

Midterm prototype: one complete organizer path running on in-memory sample data
(#11, #12, #13, #14, #15, #16, #18).

### Added
- Flutter web app `rideline` with a login gate, navigation shell and app theme.
- Organizer login with a hardcoded demo account.
- Dashboard with today's shuttles, open seats and a transport-license expiry warning
  (FR-01, FR-02, NFR-04).
- Routes: create a route with stops, dates and times, and view the list of routes (FR-01).
- Seat booking: book, change and cancel seats; a cancelled seat shows as available again
  (FR-02, FR-03).
- Driver assignment: assign or switch a route's driver (FR-04).
- Driver hours log with warnings at the legal limits (FR-07, NFR-03).
- Invoices generated from bookings at the press of a button (FR-06).
- Live tracking map on OpenStreetMap with a simulated GPS feed and simulated rider text/email
  notifications (FR-08).
- Reusable widgets: cards, stat cards, status pills, seat bar, license banner, page header,
  requirement tags, responsive grid, empty state and schematic map.
- Data models for routes, stops, bookings, drivers, employees, hours entries, invoices,
  notifications and transport licenses, with sample data generated relative to today.
- Unit tests for booking, compliance, invoices, tracking and licenses, plus a widget smoke test.
- Docs: README, architecture, security notes, demo script, requirements traceability,
  team split and test plan.

[Unreleased]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.8.0...HEAD
[0.8.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.5.1...v0.6.0
[0.5.1]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/abdulhafiz0-0/Software_pm/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/abdulhafiz0-0/Software_pm/releases/tag/v0.1.0
