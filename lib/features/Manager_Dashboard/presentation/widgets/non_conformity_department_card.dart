import 'package:flutter/material.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/evidence_helper.dart';

class NonConformityDepartmentCard extends StatelessWidget {
  final String departmentName;
  final Map<String, List<NonConformityItemSummary>> processes;
  final ValueChanged<NonConformityItemSummary> onShowDetails;
  final ValueChanged<NonConformityItemSummary> onCreateCar;

  const NonConformityDepartmentCard({
    super.key,
    required this.departmentName,
    required this.processes,
    required this.onShowDetails,
    required this.onCreateCar,
  });

  @override
  Widget build(BuildContext context) {
    final total = processes.values.fold<int>(
      0,
      (sum, list) => sum + list.length,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: true,
        backgroundColor: Colors.white,
        collapsedBackgroundColor: Colors.white,
        leading: const CircleAvatar(
          backgroundColor: AppColors.primaryMaroonLight,
          child: Icon(
            Icons.apartment_outlined,
            color: AppColors.primaryMaroon,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                departmentName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.dangerRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$total عدم توافق',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dangerRed,
                ),
              ),
            ),
          ],
        ),
        children: [
          for (final entry in processes.entries)
            _ProcessSection(
              processName: entry.key,
              items: entry.value,
              onShowDetails: onShowDetails,
              onCreateCar: onCreateCar,
            ),
        ],
      ),
    );
  }
}

class _ProcessSection extends StatelessWidget {
  final String processName;
  final List<NonConformityItemSummary> items;
  final ValueChanged<NonConformityItemSummary> onShowDetails;
  final ValueChanged<NonConformityItemSummary> onCreateCar;

  const _ProcessSection({
    required this.processName,
    required this.items,
    required this.onShowDetails,
    required this.onCreateCar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: true,
          backgroundColor: AppColors.background,
          collapsedBackgroundColor: AppColors.background,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          title: Row(
            children: [
              const Icon(
                Icons.settings_suggest_outlined,
                size: 18,
                color: AppColors.primaryMaroon,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  processName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.primaryMaroon,
                  ),
                ),
              ),
              Text(
                '${items.length} بنود غير مطابقة',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dangerRed,
                ),
              ),
            ],
          ),
          children: [for (final item in items) _buildItemRow(context, item)],
        ),
      ),
    );
  }

  Widget _buildItemRow(BuildContext context, NonConformityItemSummary item) {
    final evidence = EvidenceHelper.parse(item.physicalEvidence);
    final evidenceText = evidence.text.trim();

    return InkWell(
      onTap: () => onShowDetails(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.dangerRed.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'بند ${item.itemNumber}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dangerRed,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.requirement,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (evidenceText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'الدليل المادي: $evidenceText',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (evidence.hasFile) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        for (final path in evidence.files)
                          InkWell(
                            onTap: () =>
                                EvidenceHelper.openAttachment(context, path),
                            child: Text(
                              'فتح المرفق: ${EvidenceHelper.fileNameFor(path)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryMaroon,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'مراجعة رقم: ${item.auditNumber} • المراجع: ${item.auditorName}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: () => onShowDetails(item),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('التفاصيل'),
                ),
                ElevatedButton.icon(
                  onPressed: () => onCreateCar(item),
                  icon: const Icon(Icons.assignment_add, size: 16),
                  label: const Text('طلب إجراء تصحيحي'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
