import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/dashboard_actions.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../cubit/manager_dashboard_cubit.dart';

/// Navigation and checklist-opening actions for the manager dashboard.
class ManagerDashboardActions extends DashboardActions {
  const ManagerDashboardActions({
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
    if (section == SidebarSection.myAudits) {
      shell.loadAuditsList();
    }
    if (section == SidebarSection.home) {
      context.read<ManagerDashboardCubit>().loadAll(silent: true);
    }
  }

  @override
  Future<void> onAfterChecklistClosed(BuildContext context) async {
    context.read<ManagerDashboardCubit>().loadAll(silent: true);
  }
}
