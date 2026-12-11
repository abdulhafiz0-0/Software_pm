import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rideline/screens/employees_screen.dart';
import 'package:rideline/services/app_state.dart';

void main() {
  test('add, edit and validate an employee', () {
    final state = AppState(today: DateTime(2026, 10, 21));
    final count = state.employees.length;

    expect(state.saveEmployee(name: ' ', department: 'IT', phone: '1', email: 'a@b.uz'), isNotNull);
    expect(state.saveEmployee(name: 'A B', department: 'IT', phone: '1', email: 'bad'), isNotNull);
    expect(state.saveEmployee(name: 'A B', department: 'IT', phone: '1', email: 'DILNOZA@example.uz'), isNotNull);

    expect(state.saveEmployee(name: 'Ali Valiyev', department: 'IT', phone: '1', email: 'ali@example.uz'), isNull);
    expect(state.employees.length, count + 1);
    final id = state.employees.last.id;
    expect(state.saveEmployee(id: id, name: 'Ali V', department: 'HR', phone: '2', email: 'ali@example.uz'), isNull);
    expect(state.employeeById(id).name, 'Ali V');
    expect(state.employees.length, count + 1);
  });

  test('delete frees upcoming seats, keeps history and never reuses the id', () {
    final state = AppState(today: DateTime(2026, 10, 21));
    final booking = state.bookings.firstWhere((b) => b.isActive && !b.date.isBefore(state.today));
    final id = booking.employeeId;
    final past = state.bookings.where((b) => b.isActive && b.employeeId == id && b.date.isBefore(state.today)).length;

    state.deleteEmployee(id);

    expect(state.employees.any((e) => e.id == id), isFalse);
    expect(state.employeeById(id).id, id);
    expect(state.bookings.any((b) => b.isActive && b.employeeId == id && !b.date.isBefore(state.today)), isFalse);
    expect(state.bookings.where((b) => b.isActive && b.employeeId == id).length, past);
    state.saveEmployee(name: 'N N', department: 'IT', phone: '1', email: 'n@example.uz');
    expect(state.employees.last.id, isNot(id));
  });

  testWidgets('add and delete from the screen', (tester) async {
    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AppState(today: DateTime(2026, 10, 21)),
      child: const MaterialApp(home: Scaffold(body: EmployeesScreen())),
    ));

    await tester.tap(find.byKey(const Key('add_employee')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('employee_name')), 'Ali Valiyev');
    await tester.enterText(find.byKey(const Key('employee_department')), 'IT');
    await tester.enterText(find.byKey(const Key('employee_phone')), '+998 90 100 00 15');
    await tester.enterText(find.byKey(const Key('employee_email')), 'ali@example.uz');
    await tester.tap(find.byKey(const Key('save_employee')));
    await tester.pumpAndSettle();
    expect(find.text('Ali Valiyev'), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete_e15')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete_employee')));
    await tester.pumpAndSettle();
    expect(find.text('Ali Valiyev'), findsNothing);
  });
}
