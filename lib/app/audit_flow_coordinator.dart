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

    if (claim.reopened && claim.auditNumber != null) {
      deps.syncService.consumeClaimedAuditNumber(process.id);
      await openAuditByNumber(
        context,
        user: user,
        onLogout: onLogout,
        onNavigateSection: onNavigateSection,
        auditNumber: claim.auditNumber!,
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
  }) {
    return openAuditByNumber(
      context,
      user: user,
      onLogout: onLogout,
      onNavigateSection: onNavigateSection,
      auditNumber: audit.auditNumber,
      fallbackId: audit.id,
    );
  }

  Future<void> openAuditByNumber(
    BuildContext context, {
    required UserEntity user,
    required VoidCallback onLogout,
    required ValueChanged<SidebarSection> onNavigateSection,
    required String auditNumber,
    int? fallbackId,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeCtx) => _RemoteAuditLoaderPage(
          auditNumber: auditNumber,
          fallbackId: fallbackId,
          deps: deps,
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

/// Immediately pushes a smooth loading screen while fetching the audit from
/// the server, avoiding any UI freeze/lag before opening the checklist.
class _RemoteAuditLoaderPage extends StatefulWidget {
  final String auditNumber;
  final int? fallbackId;
  final AppDependencies deps;
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;
  final Future<void> Function(AuditEntity audit, int nonConformitiesCount)
  onOpenAuditReport;

  const _RemoteAuditLoaderPage({
    required this.auditNumber,
    required this.fallbackId,
    required this.deps,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
    required this.onOpenAuditReport,
  });

  @override
  State<_RemoteAuditLoaderPage> createState() => _RemoteAuditLoaderPageState();
}

class _RemoteAuditLoaderPageState extends State<_RemoteAuditLoaderPage> {
  late final Future<int?> _loadFuture = widget.deps.syncService
      .ensureAuditInLocalDbByNumber(widget.auditNumber)
      .then((id) => id ?? widget.fallbackId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int?>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text(
                    'جاري تحميل بيانات المراجعة من السيرفر...',
                    style: TextStyle(fontSize: 13.5),
                  ),
                ],
              ),
            ),
          );
        }

        final localId = snapshot.data;
        if (localId == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('تعذر فتح المراجعة')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تعذر تحميل بيانات المراجعة من السيرفر.'),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('رجوع'),
                  ),
                ],
              ),
            ),
          );
        }

        return BlocProvider(
          create: (_) => QuestionsCubit(
            createOrLoadAuditUseCase: widget.deps.createOrLoadAuditUseCase,
            saveQuestionsUseCase: widget.deps.saveQuestionsUseCase,
          )..loadExistingAudit(localId),
          child: ListOfQuestionsPage(
            user: widget.user,
            onLogout: widget.onLogout,
            onNavigateSection: widget.onNavigateSection,
            onOpenAuditReport: widget.onOpenAuditReport,
          ),
        );
      },
    );
  }
}
