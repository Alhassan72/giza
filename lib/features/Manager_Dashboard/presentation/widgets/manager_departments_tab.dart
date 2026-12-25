import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../shared/constants/audit_status.dart';
import '../../../../shared/entities/department_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';
import 'manager_department_dialogs.dart';

class ManagerDepartmentsTab extends StatelessWidget {
  final List<DepartmentEntity> departments;
  final List<ServerAuditSummary> audits;

  const ManagerDepartmentsTab({
    super.key,
    required this.departments,
    required this.audits,
  });

  ServerAuditSummary? _latestAuditFor(String deptName, String procName) {
    for (final a in audits) {
      if (a.departmentName == deptName && a.processName == procName) return a;
    }
    return null;
  }

  Future<void> _confirmToggle(
    BuildContext context,
    String auditNumber, {
    required bool reopen,
  }) async {
    final cubit = context.read<ManagerDashboardCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: reopen ? 'فتح المراجعة للتعديل' : 'إغلاق المراجعة',
      message: reopen
          ? 'هل تريد فتح المراجعة رقم $auditNumber للتعديل؟ ستظل البيانات السابقة محفوظة ويمكن لأي مراجع الدخول والتعديل عليها.'
          : 'هل تريد إغلاق المراجعة رقم $auditNumber كمعتمدة؟ لن يتمكن الموظفون من التعديل عليها (عرض للقراءة فقط).',
      confirmLabel: reopen ? 'فتح للتعديل' : 'إغلاق كمعتمدة',
      confirmColor: reopen ? const Color(0xFFD97706) : AppColors.successGreen,
    );
    if (confirmed) await cubit.toggleAuditStatus(auditNumber, reopen: reopen);
  }

  Future<void> _confirmRelease(BuildContext context, String auditNumber) async {
    final cubit = context.read<ManagerDashboardCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'فك حجز المراجعة',
      message:
          'هل تريد فك حجز المراجعة رقم $auditNumber؟ سيتم حذف المسودة الحالية لإتاحة العملية لمراجع آخر.',
      confirmLabel: 'فك الحجز',
      confirmColor: AppColors.dangerRed,
    );
    if (confirmed) await cubit.releaseAuditLock(auditNumber);
  }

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
                    const Text(
                      'الإدارات والعمليات',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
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
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Text(
                      '${dept.processes.length} عملية',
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
                        _buildProcessTile(context, dept.name, proc.id, proc.name, proc.description),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProcessTile(
    BuildContext context,
    String deptName,
    int procId,
    String procName,
    String procDescription,
  ) {
    final audit = _latestAuditFor(deptName, procName);
    final isApproved = audit != null && AuditStatus.isApproved(audit.status);

    return ListTile(
      dense: true,
      title: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(procName, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (audit != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: (isApproved ? AppColors.successGreen : const Color(0xFFD97706))
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                audit.status,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: isApproved ? AppColors.successGreen : const Color(0xFFB45309),
                ),
              ),
            ),
        ],
      ),
      subtitle: Text(procDescription),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (audit != null && isApproved)
            TextButton.icon(
              onPressed: () =>
                  _confirmToggle(context, audit.auditNumber, reopen: true),
              icon: const Icon(
                Icons.edit_note_outlined,
                size: 17,
                color: Color(0xFFD97706),
              ),
              label: const Text(
                'فتح للتعديل',
                style: TextStyle(fontSize: 11.5, color: Color(0xFFB45309)),
              ),
            ),
          if (audit != null && !isApproved) ...[
            TextButton.icon(
              onPressed: () =>
                  _confirmToggle(context, audit.auditNumber, reopen: false),
              icon: const Icon(
                Icons.lock_outline,
                size: 16,
                color: AppColors.successGreen,
              ),
              label: const Text(
                'إغلاق كمعتمدة',
                style: TextStyle(fontSize: 11.5, color: AppColors.successGreen),
              ),
            ),
            TextButton.icon(
              onPressed: () => _confirmRelease(context, audit.auditNumber),
              icon: const Icon(
                Icons.lock_open_outlined,
                size: 16,
                color: AppColors.dangerRed,
              ),
              label: const Text(
                'فك الحجز',
                style: TextStyle(fontSize: 11.5, color: AppColors.dangerRed),
              ),
            ),
          ],
          IconButton(
            onPressed: () =>
                context.read<ManagerDashboardCubit>().deleteProcess(procId),
            icon: const Icon(
              Icons.close,
              size: 17,
              color: AppColors.dangerRed,
            ),
          ),
        ],
      ),
    );
  }
}
