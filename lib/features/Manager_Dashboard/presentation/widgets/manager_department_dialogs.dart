import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/entities/department_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';

class ManagerDepartmentDialogs {
  ManagerDepartmentDialogs._();

  static Future<void> showNewCycle(
    BuildContext context,
    String currentCycle,
  ) async {
    final cubit = context.read<ManagerDashboardCubit>();
    final ctrl = TextEditingController(text: '${currentCycle}_NEW');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('بدء دورة مراجعة جديدة'),
        content: TextField(
          controller: ctrl,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            labelText: 'اسم / رمز الدورة الجديدة (مثال: 2026-H2)',
            isDense: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              cubit.startNewCycle(ctrl.text);
              Navigator.of(ctx).pop();
            },
            child: const Text('تفعيل الدورة الجديدة'),
          ),
        ],
      ),
    );
  }

  static Future<void> showAddDepartment(BuildContext context) async {
    final cubit = context.read<ManagerDashboardCubit>();
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة إدارة جديدة'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'اسم الإدارة',
            isDense: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              cubit.addDepartment(ctrl.text);
              Navigator.of(ctx).pop();
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  static Future<void> showAddProcess(
    BuildContext context,
    DepartmentEntity dept,
  ) async {
    final cubit = context.read<ManagerDashboardCubit>();
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('إضافة عملية لـ ${dept.name}'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم العملية',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: codeCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'كود العملية (مثال: QSE:04 / P:08)',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'وصف مختصر',
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              cubit.addProcess(
                departmentId: dept.id,
                name: nameCtrl.text,
                code: codeCtrl.text,
                description: descCtrl.text,
              );
              Navigator.of(ctx).pop();
            },
            child: const Text('إضافة العملية'),
          ),
        ],
      ),
    );
  }
}
