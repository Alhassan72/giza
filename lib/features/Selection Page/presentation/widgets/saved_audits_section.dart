import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../../../../shared/entities/audit_entity.dart';
import 'saved_audits_view.dart';

/// "My audits" section shared by the auditor and manager dashboards.
class SavedAuditsSection extends StatelessWidget {
  final AppShellState shell;
  final ValueChanged<AuditEntity> onOpenAudit;

  const SavedAuditsSection({
    super.key,
    required this.shell,
    required this.onOpenAudit,
  });

  @override
  Widget build(BuildContext context) {
    return SavedAuditsView(
      isLoading: shell.isLoadingAudits,
      audits: shell.savedAudits,
      onStartNew: () =>
          context.read<AppShellCubit>().selectSection(SidebarSection.newAudit),
      onOpenAudit: onOpenAudit,
    );
  }
}
