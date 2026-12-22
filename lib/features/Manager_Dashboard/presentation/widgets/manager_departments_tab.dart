import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/department_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';
import 'manager_department_dialogs.dart';

class ManagerDepartmentsTab extends StatelessWidget {
  final List<DepartmentEntity> departments;
  final String currentCycle;

  const ManagerDepartmentsTab({
    super.key,
    required this.departments,
    required this.currentCycle,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'الإدارات والعمليات ودورة المراجعة',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'الدورة الحالية: $currentCycle',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.primaryMaroon,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          ManagerDepartmentDialogs.showAddDepartment(context),
                      icon: const Icon(Icons.add_business_outlined, size: 18),
                      label: const Text('إضافة إدارة'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final dept in departments)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ExpansionTile(
                    title: Text(
                      dept.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                    subtitle: Text(
                      '${dept.processes.length} عملية تابعة',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: () =>
                              ManagerDepartmentDialogs.showAddProcess(
                                context,
                                dept,
                              ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('عملية'),
                        ),
                        IconButton(
                          onPressed: () => context
                              .read<ManagerDashboardCubit>()
                              .deleteDepartment(dept.id),
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 19,
                            color: AppColors.dangerRed,
                          ),
                        ),
                      ],
                    ),
                    children: [
                      for (final proc in dept.processes)
                        ListTile(
                          dense: true,
                          title: Text('${proc.name} (${proc.code})'),
                          subtitle: Text(proc.description),
                          trailing: IconButton(
                            onPressed: () => context
                                .read<ManagerDashboardCubit>()
                                .deleteProcess(proc.id),
                            icon: const Icon(
                              Icons.close,
                              size: 17,
                              color: AppColors.dangerRed,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
