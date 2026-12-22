import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/evidence_helper.dart';
import '../../../../shared/entities/user_entity.dart';
import '../../../Corrective_Action/presentation/cubit/corrective_action_form_cubit.dart';
import '../../../Corrective_Action/presentation/pages/corrective_action_page.dart';
import '../cubit/manager_non_conformities_cubit.dart';

/// Navigation actions for the manager non-conformities section.
class ManagerNonConformitiesActions {
  final UserEntity user;
  final AppDependencies deps;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;

  const ManagerNonConformitiesActions({
    required this.user,
    required this.deps,
    required this.onLogout,
    required this.onNavigateSection,
  });

  Future<void> openCorrectiveAction(
    BuildContext context,
    NonConformityItemSummary item,
  ) async {
    final localAuditId =
        item.auditId ??
        await deps.syncService.ensureAuditInLocalDbByNumber(item.auditNumber);
    if (!context.mounted) return;

    final evidence = EvidenceHelper.displayText(item.physicalEvidence).trim();
    final desc = StringBuffer()
      ..writeln(
        'الإدارة: ${item.departmentName} — العملية: ${item.processName}',
      )
      ..writeln('رقم البند (${item.itemNumber}): ${item.requirement}');
    if (evidence.isNotEmpty) desc.write('الدليل المادي: $evidence');

    final claim = await deps.syncService.claimNonConformityForCar(
      auditNumber: item.auditNumber,
      itemNumber: item.itemNumber,
      requesterName: user.fullName,
      requesterUsername: user.username,
      description: desc.toString().trim(),
    );
    if (!context.mounted) return;
    if (!claim.claimed) {
      final reqNo = (claim.requestNumber ?? '').isNotEmpty
          ? ' برقم ${claim.requestNumber}'
          : '';
      final by = (claim.requesterName ?? '').isNotEmpty
          ? ' بواسطة ${claim.requesterName}'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إنشاء طلب إجراء تصحيحي لهذا البند بالفعل$reqNo$by.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.read<ManagerNonConformitiesCubit>().load();
      return;
    }

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) =>
              CorrectiveActionFormCubit(
                createUseCase: deps.createCorrectiveActionUseCase,
                saveUseCase: deps.saveCorrectiveActionUseCase,
              )..initNew(
                auditId: localAuditId,
                auditNumber: item.auditNumber,
                requesterName: user.fullName,
                requesterUsername: user.username,
                initialDescription: desc.toString().trim(),
              ),
          child: CorrectiveActionPage(
            user: user,
            onLogout: onLogout,
            onNavigateSection: onNavigateSection,
          ),
        ),
      ),
    );
    if (saved == true && context.mounted) {
      context.read<ManagerNonConformitiesCubit>().load();
    }
  }
}
