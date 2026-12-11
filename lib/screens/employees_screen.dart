import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_header.dart';
import '../widgets/responsive_grid.dart';

/// HR adds, edits and deletes the employees who ride the shuttles.
class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  String _query = '';

  Future<void> _edit([Employee? employee]) async {
    await showDialog<void>(context: context, builder: (_) => _EmployeeDialog(employee: employee));
  }

  Future<void> _delete(Employee employee) async {
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${employee.name}?'),
        content: const Text('Their seats from today on will be freed. Past trips stay in the reports.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          FilledButton(
            key: const Key('confirm_delete_employee'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) state.deleteEmployee(employee.id);
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final shown = context
        .watch<AppState>()
        .employees
        .where((e) => '${e.name} ${e.department}'.toLowerCase().contains(query))
        .toList();

    return PageBody(
      children: [
        PageHeader(
          title: 'Employees',
          subtitle: 'Manage the people who ride the shuttles.',
          actions: [
            FilledButton.icon(
              key: const Key('add_employee'),
              onPressed: _edit,
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('Add employee'),
            ),
          ],
        ),
        TextField(
          decoration: const InputDecoration(labelText: 'Search by name or department', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 14),
        if (shown.isEmpty)
          const EmptyState(icon: Icons.people_outline, title: 'No employees', message: 'Add one or change the search.')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final e in shown)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withAlpha(25),
                      child: Text(e.initials,
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                    ),
                    title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${e.department} · ${e.phone} · ${e.email}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: Key('edit_${e.id}'),
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _edit(e),
                        ),
                        IconButton(
                          key: Key('delete_${e.id}'),
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                          onPressed: () => _delete(e),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _EmployeeDialog extends StatefulWidget {
  final Employee? employee;
  const _EmployeeDialog({this.employee});

  @override
  State<_EmployeeDialog> createState() => _EmployeeDialogState();
}

class _EmployeeDialogState extends State<_EmployeeDialog> {
  late final _name = TextEditingController(text: widget.employee?.name);
  late final _department = TextEditingController(text: widget.employee?.department);
  late final _phone = TextEditingController(text: widget.employee?.phone);
  late final _email = TextEditingController(text: widget.employee?.email);
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _department, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final error = context.read<AppState>().saveEmployee(
          id: widget.employee?.id,
          name: _name.text,
          department: _department.text,
          phone: _phone.text,
          email: _email.text,
        );
    if (error == null) {
      Navigator.pop(context);
    } else {
      setState(() => _error = error);
    }
  }

  Widget _field(String key, String label, TextEditingController controller, TextInputType type) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          key: Key(key),
          controller: controller,
          keyboardType: type,
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.employee == null ? 'Add employee' : 'Edit employee'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field('employee_name', 'Full name', _name, TextInputType.name),
              _field('employee_department', 'Department', _department, TextInputType.text),
              _field('employee_phone', 'Phone', _phone, TextInputType.phone),
              _field('employee_email', 'Email', _email, TextInputType.emailAddress),
              if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(key: const Key('save_employee'), onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
