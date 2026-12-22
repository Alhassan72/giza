import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/navigation/sidebar_section.dart';
import '../features/Audit_Report/presentation/cubit/audit_report_cubit.dart';
import '../features/Audit_Report/presentation/pages/audit_report_page.dart';
import '../features/List_of_questions/presentation/cubit/questions_cubit.dart';
import '../features/List_of_questions/presentation/pages/list_of_questions_page.dart';
import '../features/Selection Page/presentation/cubit/selection_state.dart';
import '../shared/entities/audit_entity.dart';
import '../shared/entities/user_entity.dart';
import 'app_dependencies.dart';

/// Coordinates navigation between audit screens and wires their Cubits.
/// Lives in the app layer so features do not depend on each other.
class AuditFlowCoordinator {
  final AppDependencies deps;

  const AuditFlowCoordinator(this.deps);

  Future<void> openNewChecklist(
    BuildContext context, {
    required UserEntity user,
    required VoidCallback onLogout,
    required ValueChanged<SidebarSection> onNavigateSection,
    required SelectionLoaded state,
  }) async {
    final department = state.selectedDepartment;
    final process = state.selectedProcess;
    if (department == null || process == null) return;

    final claim = await deps.syncService.claimProcessForAudit(
      auditorId: user.id,
      auditorName: user.fullName,
      auditorUsername: user.username,
      departmentId: department.id,
      departmentName: department.name,
      processId: process.id,
      processName: process.name,
      processCode: process.code,
      plannedDate: state.plannedDate,
    );
    if (!context.mounted) return;
    if (!claim.claimed) {
      final holder = (claim.holderName ?? '').isNotEmpty
          ? ' للمراجع ${claim.holderName}'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('هذه العملية محجوزة حالياً$holder. يرجى اختيار عملية أخرى.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await _pushChecklist(
      context,
      user: user,
      onLogout: onLogout,
      onNavigateSection: onNavigateSection,
      createCubit: () =>
          QuestionsCubit(
            createOrLoadAuditUseCase: deps.createOrLoadAuditUseCase,
            saveQuestionsUseCase: deps.saveQuestionsUseCase,
          )..startNewAudit(
            auditorId: user.id,
            auditorName: user.fullName,
            auditorUsername: user.username,
            departmentId: department.id,
            departmentName: department.name,
            processId: process.id,
            processName: process.name,
            processCode: process.code,
            plannedDate: state.plannedDate,
          ),
    );
  }

  Future<void> openExistingAudit(
    BuildContext context, {
    required UserEntity user,
    required VoidCallback onLogout,
    required ValueChanged<SidebarSection> onNavigateSection,
    required AuditEntity audit,
  }) async {
    final localId =
        await deps.syncService.ensureAuditInLocalDbByNumber(
          audit.auditNumber,
        ) ??
        audit.id;
    if (localId == null || !context.mounted) return;

    await _pushChecklist(
      context,
      user: user,
      onLogout: onLogout,
      onNavigateSection: onNavigateSection,
      createCubit: () => QuestionsCubit(
        createOrLoadAuditUseCase: deps.createOrLoadAuditUseCase,
        saveQuestionsUseCase: deps.saveQuestionsUseCase,
      )..loadExistingAudit(localId),
    );
  }

  Future<void> openAuditByNumber(
    BuildContext context, {
    required UserEntity user,
    required VoidCallback onLogout,
    required ValueChanged<SidebarSection> onNavigateSection,
    required String auditNumber,
  }) async {
    final localId = await deps.syncService.ensureAuditInLocalDbByNumber(
      auditNumber,
    );
    if (localId == null || !context.mounted) return;

    await _pushChecklist(
      context,
      user: user,
      onLogout: onLogout,
      onNavigateSection: onNavigateSection,
      createCubit: () => QuestionsCubit(
        createOrLoadAuditUseCase: deps.createOrLoadAuditUseCase,
        saveQuestionsUseCase: deps.saveQuestionsUseCase,
      )..loadExistingAudit(localId),
    );
  }

  Future<void> _pushChecklist(
    BuildContext context, {
    required UserEntity user,
    required VoidCallback onLogout,
    required ValueChanged<SidebarSection> onNavigateSection,
    required QuestionsCubit Function() createCubit,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => createCubit(),
          child: ListOfQuestionsPage(
            user: user,
            onLogout: onLogout,
            onNavigateSection: onNavigateSection,
            onOpenAuditReport: (audit, nonConformitiesCount) =>
                _openAuditReport(
                  context,
                  user: user,
                  onLogout: onLogout,
                  onNavigateSection: onNavigateSection,
                  audit: audit,
                  nonConformitiesCount: nonConformitiesCount,
                ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAuditReport(
    BuildContext context, {
    required UserEntity user,
    required VoidCallback onLogout,
    required ValueChanged<SidebarSection> onNavigateSection,
    required AuditEntity audit,
    required int nonConformitiesCount,
  }) async {
    final preloadedReport = await deps.loadOrInitAuditReportUseCase(
      audit: audit,
      nonConformitiesCount: nonConformitiesCount,
    );
    if (!context.mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => AuditReportCubit(
            loadOrInitUseCase: deps.loadOrInitAuditReportUseCase,
            saveReportUseCase: deps.saveAuditReportUseCase,
          )..setPreloaded(audit: audit, report: preloadedReport),
          child: AuditReportPage(
            user: user,
            onLogout: onLogout,
            onNavigateSection: onNavigateSection,
          ),
        ),
      ),
    );
  }
}
