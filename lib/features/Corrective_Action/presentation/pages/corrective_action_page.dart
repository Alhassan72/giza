import 'package:flutter/material.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../shared/entities/user_entity.dart';
import '../widgets/corrective_action_body.dart';

class CorrectiveActionPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;

  const CorrectiveActionPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
  });

  @override
  Widget build(BuildContext context) {
    return AppShell(
      user: user,
      onLogout: onLogout,
      onNavigateSection: onNavigateSection,
      activeSection: SidebarSection.correctiveActionsLog,
      child: const CorrectiveActionBody(),
    );
  }
}
