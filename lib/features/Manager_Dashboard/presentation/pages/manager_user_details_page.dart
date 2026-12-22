import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/stat_summary_grid.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import '../../../../shared/entities/user_entity.dart';
import '../cubit/manager_user_details_cubit.dart';
import '../widgets/manager_user_audits_section.dart';
import '../widgets/manager_user_cars_section.dart';
import '../widgets/manager_user_profile_card.dart';
import '../widgets/user_form_dialog.dart';

class ManagerUserDetailsPage extends StatelessWidget {
  final UserEntity targetUser;
  final List<ServerAuditSummary> allAudits;
  final List<CorrectiveActionEntity> allCars;

  const ManagerUserDetailsPage({
    super.key,
    required this.targetUser,
    required this.allAudits,
    required this.allCars,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManagerUserDetailsCubit(targetUser: targetUser),
      child: _ManagerUserDetailsView(allAudits: allAudits, allCars: allCars),
    );
  }
}

class _ManagerUserDetailsView extends StatelessWidget {
  final List<ServerAuditSummary> allAudits;
  final List<CorrectiveActionEntity> allCars;

  const _ManagerUserDetailsView({
    required this.allAudits,
    required this.allCars,
  });

  Future<void> _editUser(BuildContext context, UserEntity user) async {
    final updated = await UserFormDialog.show(context, existingUser: user);
    if (updated != null && context.mounted) {
      context.read<ManagerUserDetailsCubit>().updateUser(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ManagerUserDetailsCubit, UserEntity>(
      builder: (context, user) {
        final userAudits = allAudits
            .where(
              (a) =>
                  a.auditorUsername == user.username ||
                  a.auditorName == user.fullName,
            )
            .toList();

        final userCars = allCars
            .where(
              (c) =>
                  c.requesterUsername == user.username ||
                  c.requesterName == user.fullName,
            )
            .toList();

        final completedCount = userAudits
            .where((a) => a.status == 'مكتملة')
            .length;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            title: Text('ملف المستخدم: ${user.fullName}'),
            actions: [
              if (!user.isManager)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => _editUser(context, user),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('تعديل البيانات'),
                  ),
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ManagerUserProfileCard(user: user),
                    const SizedBox(height: 16),
                    StatSummaryGrid(
                      items: [
                        StatSummaryItem(
                          title: 'إجمالي المراجعات',
                          value: '${userAudits.length}',
                          icon: Icons.assignment_outlined,
                          color: AppColors.primaryMaroon,
                        ),
                        StatSummaryItem(
                          title: 'المكتملة',
                          value: '$completedCount',
                          icon: Icons.check_circle_outline,
                          color: AppColors.successGreen,
                        ),
                        StatSummaryItem(
                          title: 'قيد التنفيذ',
                          value: '${userAudits.length - completedCount}',
                          icon: Icons.pending_actions_outlined,
                          color: AppColors.goldAccent,
                        ),
                        StatSummaryItem(
                          title: 'الطلبات التصحيحية',
                          value: '${userCars.length}',
                          icon: Icons.assignment_late_outlined,
                          color: AppColors.primaryMaroon,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ManagerUserAuditsSection(audits: userAudits),
                    const SizedBox(height: 18),
                    ManagerUserCarsSection(cars: userCars),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
