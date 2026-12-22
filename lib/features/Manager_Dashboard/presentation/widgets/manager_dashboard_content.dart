import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/widgets/notifications_section.dart';
import '../../../../shared/entities/user_entity.dart';
import '../../../Corrective_Action/presentation/widgets/corrective_actions_log_section.dart';
import '../../../Selection Page/presentation/cubit/selection_cubit.dart';
import '../../../Selection Page/presentation/widgets/saved_audits_section.dart';
import '../../../Selection Page/presentation/widgets/selection_body.dart';
import '../controllers/manager_dashboard_actions.dart';
import '../controllers/manager_non_conformities_actions.dart';
import '../cubit/manager_dashboard_cubit.dart';
import '../cubit/manager_dashboard_state.dart';
import '../cubit/manager_non_conformities_cubit.dart';
import 'manager_audits_tab.dart';
import 'manager_departments_tab.dart';
import 'manager_non_conformities_view.dart';
import 'manager_users_tab.dart';

/// Renders the active section of the manager dashboard.
class ManagerDashboardContent extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;
  final AppShellState shell;
  final ManagerDashboardActions actions;

  const ManagerDashboardContent({
    super.key,
    required this.user,
    required this.onLogout,
    required this.deps,
    required this.shell,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    void navigate(SidebarSection section) =>
        actions.navigateSection(context, section, fromDrawer: false);

    if (shell.activeSection == SidebarSection.newAudit) {
      return BlocProvider(
        create: (_) => SelectionCubit(
          getDepartmentsUseCase: deps.getDepartmentsUseCase,
          syncService: deps.syncService,
        )..loadDepartments(),
        child: SelectionBody(
          onStartAudit: (state) => actions.openNewChecklist(context, state),
        ),
      );
    }
    if (shell.activeSection == SidebarSection.myAudits) {
      return SavedAuditsSection(
        shell: shell,
        onOpenAudit: (audit) => actions.openExistingAudit(context, audit),
      );
    }
    if (shell.activeSection == SidebarSection.notifications) {
      return NotificationsSection(
        user: user,
        onOpenAuditNumber: (auditNumber) =>
            actions.openAuditByNumber(context, auditNumber),
      );
    }
    if (shell.activeSection == SidebarSection.correctiveActionRequest) {
      return BlocProvider(
        create: (_) => ManagerNonConformitiesCubit(
          loadItems: () => deps.syncService.loadAllNonConformityItems(),
        )..load(),
        child: ManagerNonConformitiesView(
          actions: ManagerNonConformitiesActions(
            user: user,
            deps: deps,
            onLogout: onLogout,
            onNavigateSection: navigate,
          ),
        ),
      );
    }
    if (shell.activeSection == SidebarSection.correctiveActionsLog) {
      return CorrectiveActionsLogSection(
        user: user,
        onLogout: onLogout,
        onBackHome: () =>
            context.read<AppShellCubit>().selectSection(SidebarSection.home),
        onNavigateSection: navigate,
        deps: deps,
      );
    }
    return BlocConsumer<ManagerDashboardCubit, ManagerDashboardState>(
      listener: (context, state) {
        if (state is ManagerDashboardLoaded) {
          AppFeedback.showResult(
            context,
            message: state.feedbackMessage,
            isError: state.isErrorFeedback,
          );
        }
      },
      builder: (context, state) {
        if (state is ManagerDashboardLoading ||
            state is ManagerDashboardInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ManagerDashboardError) {
          return Center(child: Text(state.message));
        }
        final loaded = state as ManagerDashboardLoaded;
        return TabBarView(
          children: [
            ManagerAuditsTab(
              state: loaded,
              onOpenAuditNumber: (auditNumber) =>
                  actions.openAuditByNumber(context, auditNumber),
            ),
            ManagerUsersTab(
              users: loaded.users,
              allAudits: loaded.audits,
              loadAllCars: () =>
                  deps.getAllCorrectiveActionsUseCase(isManager: true),
            ),
            ManagerDepartmentsTab(
              departments: loaded.departments,
              currentCycle: loaded.currentCycle,
            ),
          ],
        );
      },
    );
  }
}
