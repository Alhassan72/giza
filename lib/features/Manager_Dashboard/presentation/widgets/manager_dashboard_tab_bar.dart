import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

/// Header tabs for the manager dashboard home section.
class ManagerDashboardTabBar extends StatelessWidget {
  const ManagerDashboardTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: const TabBar(
        labelColor: AppColors.primaryMaroon,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primaryMaroon,
        tabs: [
          Tab(
            icon: Icon(Icons.dashboard_outlined),
            text: 'متابعة المراجعات والمستندات',
          ),
          Tab(icon: Icon(Icons.people_outline), text: 'إدارة المستخدمين'),
          Tab(icon: Icon(Icons.apartment_outlined), text: 'الإدارات والعمليات'),
        ],
      ),
    );
  }
}
