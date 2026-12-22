import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/audit_entity.dart';

class SavedAuditsView extends StatelessWidget {
  final bool isLoading;
  final List<AuditEntity> audits;
  final VoidCallback onStartNew;
  final ValueChanged<AuditEntity> onOpenAudit;

  const SavedAuditsView({
    super.key,
    required this.isLoading,
    required this.audits,
    required this.onStartNew,
    required this.onOpenAudit,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'تمت الموافقة':
      case 'مكتملة':
        return AppColors.successGreen;
      case 'تحت الانتظار':
        return AppColors.goldBadgeText;
      case 'تحتاج إعادة نظر':
        return AppColors.dangerRed;
      default:
        return AppColors.primaryMaroon;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'مراجعاتي المحفوظة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: onStartNew,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('بدء مراجعة جديدة'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : audits.isEmpty
                    ? _emptyState()
                    : ListView.separated(
                        itemCount: audits.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final audit = audits[index];
                          final statusColor = _statusColor(audit.status);
                          return ListTile(
                            tileColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            leading: const CircleAvatar(
                              backgroundColor: AppColors.primaryMaroonLight,
                              child: Icon(
                                Icons.assignment_outlined,
                                color: AppColors.primaryMaroon,
                              ),
                            ),
                            title: Text(
                              '${audit.auditNumber} — ${audit.departmentName} (${audit.processName})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'المراجع: ${audit.auditorName} • التاريخ: ${audit.plannedDate}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      audit.status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: ElevatedButton(
                              onPressed: () => onOpenAudit(audit),
                              child: const Text('فتح / استكمال'),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'لا توجد مراجعات محفوظة حتى الآن.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
