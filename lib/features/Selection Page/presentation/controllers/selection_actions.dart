import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dashboard_actions.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../cubit/selection_cubit.dart';

/// Navigation and checklist-opening actions for the auditor dashboard.
class SelectionActions extends DashboardActions {
  const SelectionActions({
    required super.user,
    required super.onLogout,
    required super.deps,
  });

  @override
  void onSectionActivated(
    BuildContext context,
    AppShellCubit shell,
    SidebarSection section,
  ) {
    if (section == SidebarSection.home || section == SidebarSection.myAudits) {
      shell.loadAuditsList();
    }
    if (section == SidebarSection.newAudit) {
      context.read<SelectionCubit>().refreshLocks();
    }
  }

  @override
  Future<void> onAfterChecklistClosed(BuildContext context) async {
    context.read<SelectionCubit>().refreshLocks();
  }

  void startNewAudit(BuildContext context) {
    context.read<AppShellCubit>().selectSection(SidebarSection.newAudit);
    context.read<SelectionCubit>().refreshLocks();
  }

  void viewAllAudits(BuildContext context) {
    final shell = context.read<AppShellCubit>();
    shell.selectSection(SidebarSection.myAudits);
    shell.loadAuditsList();
  }
}
