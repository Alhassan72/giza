import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/stat_summary_grid.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/user_entity.dart';

class AuditorHomeView extends StatelessWidget {
  final UserEntity user;
  final bool isLoading;
  final List<AuditEntity> audits;
  final VoidCallback onStartNewAudit;
  final VoidCallback onViewAllAudits;
  final ValueChanged<AuditEntity> onOpenAudit;

  const AuditorHomeView({
    super.key,
    required this.user,
    required this.isLoading,
    required this.audits,
    required this.onStartNewAudit,
    required this.onViewAllAudits,
    required this.onOpenAudit,
  });

  int _progressFor(String status) {
    if (status == 'تمت الموافقة' || status == 'مكتملة') return 100;
    if (status == 'تحت الانتظار') return 90;
    if (status == 'تحتاج إعادة نظر') return 60;
    if (status == 'تقرير المراجعة قيد التنفيذ') return 75;
    if (status == 'قائمة الأسئلة مكتملة') return 50;
    if (status == 'قائمة الأسئلة قيد التنفيذ') return 30;
    return 15;
  }

  @override
  Widget build(BuildContext context) {
    final total = audits.length;
    final completed = audits
        .where((a) => a.status == 'تمت الموافقة' || a.status == 'مكتملة')
        .length;
    final avg = total == 0
        ? 0
        : (audits.fold<int>(0, (s, a) => s + _progressFor(a.status)) / total)
              .round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WelcomeBanner(user: user, onStartNewAudit: onStartNewAudit),
              const SizedBox(height: 18),
              StatSummaryGrid(
                items: [
                  StatSummaryItem(
                    title: 'إجمالي مراجعاتي',
                    value: '$total',
                    icon: Icons.assignment_outlined,
                    color: AppColors.primaryMaroon,
                  ),
                  StatSummaryItem(
                    title: 'المكتملة',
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
                    title: 'متوسط الإنجاز',
                    value: '$avg%',
                    icon: Icons.trending_up,
                    color: AppColors.primaryMaroon,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _RecentAuditsCard(
                isLoading: isLoading,
                audits: audits,
                onStartNewAudit: onStartNewAudit,
                onViewAllAudits: onViewAllAudits,
                onOpenAudit: onOpenAudit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onStartNewAudit;

  const _WelcomeBanner({required this.user, required this.onStartNewAudit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مرحباً، ${user.fullName}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'لوحة متابعة مراجعاتك الداخلية وإحصائيات الإنجاز',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: onStartNewAudit,
            icon: const Icon(Icons.add_circle_outline, size: 19),
            label: const Text('بدء مراجعة جديدة'),
          ),
        ],
      ),
    );
  }
}

class _RecentAuditsCard extends StatelessWidget {
  final bool isLoading;
  final List<AuditEntity> audits;
  final VoidCallback onStartNewAudit;
  final VoidCallback onViewAllAudits;
  final ValueChanged<AuditEntity> onOpenAudit;

  const _RecentAuditsCard({
    required this.isLoading,
    required this.audits,
    required this.onStartNewAudit,
    required this.onViewAllAudits,
    required this.onOpenAudit,
  });

  @override
  Widget build(BuildContext context) {
    final recent = audits.take(6).toList();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'أحدث المراجعات',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              if (audits.isNotEmpty)
                TextButton(
                  onPressed: onViewAllAudits,
                  child: const Text('عرض الكل'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (recent.isEmpty)
            Center(
              child: OutlinedButton.icon(
                onPressed: onStartNewAudit,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('ابدأ أول مراجعة الآن'),
              ),
            )
          else
            for (final a in recent)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  '${a.auditNumber} — ${a.departmentName} (${a.processName})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                subtitle: Text(
                  'التاريخ المخطط: ${a.plannedDate} • ${a.status}',
                ),
                trailing: ElevatedButton(
                  onPressed: () => onOpenAudit(a),
                  child: Text(a.status == 'مكتملة' ? 'عرض' : 'استكمال'),
                ),
              ),
        ],
      ),
    );
  }
}
