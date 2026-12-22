import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import '../../../../shared/entities/user_entity.dart';
import '../cubit/manager_dashboard_cubit.dart';
import '../pages/manager_user_details_page.dart';
import 'user_form_dialog.dart';

class ManagerUsersTab extends StatelessWidget {
  final List<UserEntity> users;
  final List<ServerAuditSummary> allAudits;
  final Future<List<CorrectiveActionEntity>> Function() loadAllCars;

  const ManagerUsersTab({
    super.key,
    required this.users,
    required this.allAudits,
    required this.loadAllCars,
  });

  Future<void> _openUserDetails(BuildContext context, UserEntity user) async {
    final cubit = context.read<ManagerDashboardCubit>();
    final cars = await loadAllCars();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: ManagerUserDetailsPage(
            targetUser: user,
            allAudits: allAudits,
            allCars: cars,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'إدارة المستخدمين والصلاحيات',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => UserFormDialog.show(context),
                      icon: const Icon(Icons.person_add_outlined, size: 18),
                      label: const Text('إضافة مستخدم'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final u in users)
                  InkWell(
                    onTap: () => _openUserDetails(context, u),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: u.isManager
                                ? AppColors.goldAccent
                                : AppColors.primaryMaroon,
                            child: Icon(
                              u.isManager
                                  ? Icons.admin_panel_settings_outlined
                                  : Icons.person_outline,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'اسم المستخدم: ${u.username} • ${u.title} • ${u.isManager ? "مدير" : "مراجع"}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!u.isManager) ...[
                            IconButton(
                              onPressed: () =>
                                  UserFormDialog.show(context, existingUser: u),
                              tooltip: 'تعديل البيانات',
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppColors.primaryMaroon,
                              ),
                            ),
                            IconButton(
                              onPressed: () => context
                                  .read<ManagerDashboardCubit>()
                                  .deleteUser(u.id),
                              tooltip: 'حذف المستخدم',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.dangerRed,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
