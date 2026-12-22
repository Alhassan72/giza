import 'package:flutter/material.dart';

import '../navigation/sidebar_section.dart';
import '../strings/app_strings.dart';
import '../utils/app_theme.dart';
import 'app_sidebar_components.dart';

export '../navigation/sidebar_section.dart';

class AppSidebar extends StatelessWidget {
  final String userFullName;
  final String userTitle;
  final SidebarSection activeSection;
  final ValueChanged<SidebarSection> onSelectSection;
  final VoidCallback? onOpenServerSettings;
  final VoidCallback onLogout;
  final int unreadNotificationsCount;
  final bool isManager;

  const AppSidebar({
    super.key,
    required this.userFullName,
    required this.userTitle,
    required this.activeSection,
    required this.onSelectSection,
    this.onOpenServerSettings,
    required this.onLogout,
    this.unreadNotificationsCount = 0,
    this.isManager = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          const SidebarHeader(),
          SidebarUserCard(userFullName: userFullName, userTitle: userTitle),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                SidebarItem(
                  icon: Icons.home_outlined,
                  label: 'الرئيسية',
                  isActive: activeSection == SidebarSection.home,
                  onTap: () => onSelectSection(SidebarSection.home),
                ),
                SidebarItem(
                  icon: Icons.add_circle_outline,
                  label: 'بدء مراجعة جديدة',
                  isActive: activeSection == SidebarSection.newAudit,
                  onTap: () => onSelectSection(SidebarSection.newAudit),
                ),
                SidebarItem(
                  icon: Icons.fact_check_outlined,
                  label: 'مراجعاتي المحفوظة',
                  isActive: activeSection == SidebarSection.myAudits,
                  onTap: () => onSelectSection(SidebarSection.myAudits),
                ),
                SidebarItem(
                  icon: Icons.notifications_outlined,
                  label: 'الإشعارات',
                  badgeCount: unreadNotificationsCount,
                  isActive: activeSection == SidebarSection.notifications,
                  onTap: () => onSelectSection(SidebarSection.notifications),
                ),
                if (isManager)
                  SidebarItem(
                    icon: Icons.build_circle_outlined,
                    label: 'طلب إجراء تصحيحي',
                    isActive:
                        activeSection == SidebarSection.correctiveActionRequest,
                    onTap: () =>
                        onSelectSection(SidebarSection.correctiveActionRequest),
                  ),
                SidebarItem(
                  icon: Icons.assignment_late_outlined,
                  label: 'سجل الأعمال التصحيحية',
                  isActive:
                      activeSection == SidebarSection.correctiveActionsLog,
                  onTap: () =>
                      onSelectSection(SidebarSection.correctiveActionsLog),
                ),
                if (onOpenServerSettings != null)
                  SidebarItem(
                    icon: Icons.dns_outlined,
                    label: 'إعدادات السيرفر والمزامنة',
                    isActive: false,
                    onTap: onOpenServerSettings!,
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                InkWell(
                  onTap: onLogout,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: const [
                        Icon(
                          Icons.logout,
                          size: 18,
                          color: AppColors.dangerRed,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'تسجيل الخروج',
                          style: TextStyle(
                            color: AppColors.dangerRed,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppStrings.formCode,
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
