import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/notification_toast.dart';
import '../../../../shared/entities/user_entity.dart';
import '../controllers/selection_actions.dart';
import '../cubit/selection_cubit.dart';
import '../widgets/selection_content.dart';

/// Root dashboard for auditors (also reused by the manager for new audits).
class SelectionPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;

  const SelectionPage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.deps,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SelectionCubit(
            getDepartmentsUseCase: deps.getDepartmentsUseCase,
            syncService: deps.syncService,
          )..loadDepartments(),
        ),
        BlocProvider(
          create: (_) => AppShellCubit(
            username: user.username,
            isManager: user.isManager,
            loadSavedAudits: () => deps.getUserAuditsUseCase(user.id),
          )..initialize(loadAudits: true),
        ),
      ],
      child: _SelectionView(user: user, onLogout: onLogout, deps: deps),
    );
  }
}

class _SelectionView extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;

  const _SelectionView({
    required this.user,
    required this.onLogout,
    required this.deps,
  });

  @override
  Widget build(BuildContext context) {
    final actions = SelectionActions(
      user: user,
      onLogout: onLogout,
      deps: deps,
    );
    return NotificationToastListener(
      onOpenNotifications: (section) =>
          actions.navigateSection(context, section, fromDrawer: false),
      child: BlocBuilder<AppShellCubit, AppShellState>(
        builder: (context, shell) {
          return AppShell(
            user: user,
            onLogout: onLogout,
            activeSection: shell.activeSection,
            unreadNotificationsCount: shell.unreadNotifications,
            onNavigateSection: (section) =>
                actions.navigateSection(context, section, fromDrawer: true),
            child: SelectionContent(
              user: user,
              onLogout: onLogout,
              deps: deps,
              shell: shell,
              actions: actions,
            ),
          );
        },
      ),
    );
  }
}
