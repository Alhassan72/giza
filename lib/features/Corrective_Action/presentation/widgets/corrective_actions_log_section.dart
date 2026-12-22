import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../shared/entities/user_entity.dart';
import '../cubit/corrective_actions_log_cubit.dart';
import 'corrective_actions_log_view.dart';

/// Corrective actions log section shared by the auditor and manager dashboards.
class CorrectiveActionsLogSection extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final VoidCallback onBackHome;
  final ValueChanged<SidebarSection> onNavigateSection;
  final AppDependencies deps;

  const CorrectiveActionsLogSection({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onBackHome,
    required this.onNavigateSection,
    required this.deps,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CorrectiveActionsLogCubit(
            getAllUseCase: deps.getAllCorrectiveActionsUseCase,
          )..loadRequests(
            requesterUsername: user.username,
            isManager: user.isManager,
          ),
      child: CorrectiveActionsLogView(
        user: user,
        onLogout: onLogout,
        onBackHome: onBackHome,
        onNavigateSection: onNavigateSection,
        createCorrectiveActionUseCase: deps.createCorrectiveActionUseCase,
        saveCorrectiveActionUseCase: deps.saveCorrectiveActionUseCase,
      ),
    );
  }
}
