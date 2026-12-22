import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/navigation/sidebar_section.dart';
import '../core/presentation/app_shell_cubit.dart';
import '../features/Selection Page/presentation/cubit/selection_state.dart';
import '../shared/entities/audit_entity.dart';
import '../shared/entities/user_entity.dart';
import 'app_dependencies.dart';
import 'audit_flow_coordinator.dart';

/// Shared navigation and checklist-opening actions used by the auditor and
/// manager dashboards. Subclasses only supply their own refresh hooks.
abstract class DashboardActions {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;

  const DashboardActions({
    required this.user,
    required this.onLogout,
    required this.deps,
  });

  /// Hook invoked after [navigateSection] selects [section] so each dashboard
  /// can refresh the state it owns.
  void onSectionActivated(
    BuildContext context,
    AppShellCubit shell,
    SidebarSection section,
  );

  /// Hook invoked after a checklist route is closed so each dashboard can
  /// refresh its own state.
  Future<void> onAfterChecklistClosed(BuildContext context);

  void navigateSection(
    BuildContext context,
    SidebarSection section, {
    required bool fromDrawer,
  }) {
    if (fromDrawer) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    final shell = context.read<AppShellCubit>();
    shell.selectSection(section);
    onSectionActivated(context, shell, section);
    shell.loadUnreadCount();
  }

  Future<void> openNewChecklist(BuildContext context, SelectionLoaded state) {
    return _pushChecklist(
      context,
      (coordinator) => coordinator.openNewChecklist(
        context,
        user: user,
        onLogout: onLogout,
        onNavigateSection: (section) =>
            navigateSection(context, section, fromDrawer: false),
        state: state,
      ),
    );
  }

  Future<void> openExistingAudit(BuildContext context, AuditEntity audit) {
    return _pushChecklist(
      context,
      (coordinator) => coordinator.openExistingAudit(
        context,
        user: user,
        onLogout: onLogout,
        onNavigateSection: (section) =>
            navigateSection(context, section, fromDrawer: false),
        audit: audit,
      ),
    );
  }

  Future<void> openAuditByNumber(BuildContext context, String auditNumber) {
    return _pushChecklist(
      context,
      (coordinator) => coordinator.openAuditByNumber(
        context,
        user: user,
        onLogout: onLogout,
        onNavigateSection: (section) =>
            navigateSection(context, section, fromDrawer: false),
        auditNumber: auditNumber,
      ),
    );
  }

  Future<void> _pushChecklist(
    BuildContext context,
    Future<void> Function(AuditFlowCoordinator coordinator) open,
  ) async {
    await open(AuditFlowCoordinator(deps));
    if (!context.mounted) return;
    final shell = context.read<AppShellCubit>();
    shell.loadAuditsList();
    shell.loadUnreadCount();
    await onAfterChecklistClosed(context);
  }
}
