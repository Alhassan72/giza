import 'package:flutter/material.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../../../../core/widgets/notifications_section.dart';
import '../../../../shared/entities/user_entity.dart';
import '../../../Corrective_Action/presentation/widgets/corrective_actions_log_section.dart';
import '../controllers/selection_actions.dart';
import 'auditor_home_view.dart';
import 'saved_audits_section.dart';
import 'selection_body.dart';

/// Renders the active section of the auditor dashboard.
class SelectionContent extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;
  final AppShellState shell;
  final SelectionActions actions;

  const SelectionContent({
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

    if (shell.activeSection == SidebarSection.home) {
      return AuditorHomeView(
        user: user,
        isLoading: shell.isLoadingAudits,
        audits: shell.savedAudits,
        onStartNewAudit: () => actions.startNewAudit(context),
        onViewAllAudits: () => actions.viewAllAudits(context),
        onOpenAudit: (audit) => actions.openExistingAudit(context, audit),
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
    if (shell.activeSection == SidebarSection.correctiveActionsLog) {
      return CorrectiveActionsLogSection(
        user: user,
        onLogout: onLogout,
        onBackHome: () => navigate(SidebarSection.newAudit),
        onNavigateSection: navigate,
        deps: deps,
      );
    }
    return SelectionBody(
      onStartAudit: (state) => actions.openNewChecklist(context, state),
    );
  }
}
