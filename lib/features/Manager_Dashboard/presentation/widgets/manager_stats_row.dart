import 'package:flutter/material.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/stat_summary_grid.dart';

class ManagerStatsRow extends StatelessWidget {
  final List<ServerAuditSummary> audits;
  final String currentCycle;

  const ManagerStatsRow({
    super.key,
    required this.audits,
    required this.currentCycle,
  });

  @override
  Widget build(BuildContext context) {
    final total = audits.length;
    final completed = audits.where((a) => a.status == 'مكتملة').length;
    final avgProgress = total == 0
        ? 0
        : (audits.fold<int>(0, (s, a) => s + a.progressPercent) / total)
              .round();

    return StatSummaryGrid(
      items: [
        StatSummaryItem(
          title: 'إجمالي المراجعات ($currentCycle)',
          value: '$total',
          icon: Icons.assignment_outlined,
          color: AppColors.primaryMaroon,
        ),
        StatSummaryItem(
          title: 'المراجعات المكتملة',
          value: '$completed',
          icon: Icons.check_circle_outline,
          color: AppColors.successGreen,
        ),
        StatSummaryItem(
          title: 'قيد التنفيذ',
          value: '${total - completed}',
          icon: Icons.pending_actions_outlined,
          color: AppColors.goldAccent,
        ),
        StatSummaryItem(
          title: 'متوسط نسبة الإنجاز',
          value: '$avgProgress%',
          icon: Icons.trending_up,
          color: AppColors.primaryMaroon,
        ),
      ],
    );
  }
}
