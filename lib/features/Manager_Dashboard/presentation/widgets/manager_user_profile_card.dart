import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/user_entity.dart';

/// Profile summary card shown at the top of the user details page.
class ManagerUserProfileCard extends StatelessWidget {
  final UserEntity user;

  const ManagerUserProfileCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: user.isManager
                ? AppColors.goldAccent
                : AppColors.primaryMaroon,
            child: Icon(
              user.isManager
                  ? Icons.admin_panel_settings_outlined
                  : Icons.person_outline,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'اسم المستخدم: ${user.username}  •  المسمى الوظيفي: ${user.title}  •  الصلاحية: ${user.isManager ? "مدير" : "مراجع"}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
