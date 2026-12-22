import 'package:flutter/material.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import 'manager_audits_table.dart';

/// Audits assigned to a user, shown on the user details page.
class ManagerUserAuditsSection extends StatelessWidget {
  final List<ServerAuditSummary> audits;

  const ManagerUserAuditsSection({super.key, required this.audits});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'مراجعات المستخدم',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (audits.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'لا توجد مراجعات مسجلة لهذا المستخدم حتى الآن.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ManagerAuditsTable(items: audits),
        ],
      ),
    );
  }
}
