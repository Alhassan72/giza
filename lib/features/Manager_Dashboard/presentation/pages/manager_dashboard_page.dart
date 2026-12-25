import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/app_dependencies.dart';
import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/presentation/app_shell_cubit.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/notification_toast.dart';
import '../../../../shared/entities/user_entity.dart';
import '../controllers/manager_dashboard_actions.dart';
import '../cubit/manager_dashboard_cubit.dart';
import '../widgets/manager_dashboard_content.dart';
import '../widgets/manager_dashboard_tab_bar.dart';

class ManagerDashboardPage extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;

  const ManagerDashboardPage({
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
          create: (_) =>
              ManagerDashboardCubit(dataSource: deps.managerDataSource)
                ..loadAll(),
        ),
        BlocProvider(
          create: (_) => AppShellCubit(
            username: user.username,
            isManager: true,
            loadSavedAudits: () => deps.syncService.loadAllSavedAuditsMerged(),
          )..initialize(),
        ),
      ],
      child: _ManagerDashboardView(user: user, onLogout: onLogout, deps: deps),
    );
  }
}

class _ManagerDashboardView extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final AppDependencies deps;

  const _ManagerDashboardView({
    required this.user,
    required this.onLogout,
    required this.deps,
  });

  @override
  Widget build(BuildContext context) {
    final actions = ManagerDashboardActions(
      user: user,
      onLogout: onLogout,
      deps: deps,
    );
    return NotificationToastListener(
      onOpenNotifications: (section) =>
          actions.navigateSection(context, section, fromDrawer: false),
      child: BlocBuilder<AppShellCubit, AppShellState>(
        builder: (context, shell) {
          return DefaultTabController(
            length: 3,
            child: AppShell(
              user: user,
              onLogout: onLogout,
              activeSection: shell.activeSection,
              unreadNotificationsCount: shell.unreadNotifications,
              onNavigateSection: (section) =>
                  actions.navigateSection(context, section, fromDrawer: true),
              header: shell.activeSection == SidebarSection.home
                  ? const ManagerDashboardTabBar()
                  : null,
              child: ManagerDashboardContent(
                user: user,
                onLogout: onLogout,
                deps: deps,
                shell: shell,
                actions: actions,
              ),
            ),
          );
        },
      ),
    );
  }
}
