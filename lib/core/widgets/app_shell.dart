import 'package:flutter/material.dart';

import '../../shared/entities/user_entity.dart';
import '../utils/app_theme.dart';
import '../utils/responsive_helper.dart';
import 'app_sidebar.dart';
import 'app_top_bar.dart';

/// Shared page scaffold that provides the sidebar, optional top bar and
/// consistent background for every main screen.
class AppShell extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;
  final SidebarSection activeSection;
  final int unreadNotificationsCount;
  final Widget child;
  final Widget? header;
  final VoidCallback? onOpenServerSettings;
  final bool useDesktopSidebar;
  final bool showTopBar;

  const AppShell({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
    required this.activeSection,
    required this.child,
    this.unreadNotificationsCount = 0,
    this.header,
    this.onOpenServerSettings,
    this.useDesktopSidebar = false,
    this.showTopBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final useSidebarRow = useDesktopSidebar && isDesktop;
    final sidebar = AppSidebar(
      userFullName: user.fullName,
      userTitle: user.title,
      activeSection: activeSection,
      isManager: user.isManager,
      unreadNotificationsCount: unreadNotificationsCount,
      onSelectSection: onNavigateSection,
      onOpenServerSettings: onOpenServerSettings,
      onLogout: onLogout,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: useSidebarRow ? null : Drawer(child: sidebar),
      body: useSidebarRow
          ? Row(
              children: [
                sidebar,
                Expanded(child: child),
              ],
            )
          : Column(
              children: [
                if (showTopBar) AppTopBar(user: user),
                ?header,
                Expanded(child: child),
              ],
            ),
    );
  }
}
