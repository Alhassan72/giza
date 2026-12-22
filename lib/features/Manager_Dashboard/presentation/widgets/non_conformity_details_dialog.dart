import 'package:flutter/material.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/evidence_helper.dart';

class NonConformityDetailsDialog extends StatelessWidget {
  final NonConformityItemSummary item;
  final VoidCallback onCreateCorrectiveAction;

  const NonConformityDetailsDialog({
    super.key,
    required this.item,
    required this.onCreateCorrectiveAction,
  });

  static Future<void> show(
    BuildContext context, {
    required NonConformityItemSummary item,
    required VoidCallback onCreateCorrectiveAction,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => NonConformityDetailsDialog(
        item: item,
        onCreateCorrectiveAction: onCreateCorrectiveAction,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final evidence = EvidenceHelper.parse(item.physicalEvidence);
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primaryMaroon),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'تفاصيل بند عدم التوافق (${item.itemNumber})',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _detailRow('الإدارة:', item.departmentName),
              _detailRow(
                'العملية:',
                '${item.processName} (${item.processCode})',
              ),
              _detailRow('رقم المراجعة:', item.auditNumber),
              _detailRow('المراجع:', item.auditorName),
              _detailRow('التاريخ:', item.plannedDate),
              const Divider(height: 20),
              const Text(
                'المتطلب:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                item.requirement,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
              if (evidence.text.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'الدليل المادي (نص):',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  evidence.text,
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
              ],
              if (evidence.hasFile) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final path in evidence.files)
                      OutlinedButton.icon(
                        onPressed: () =>
                            EvidenceHelper.openAttachment(context, path),
                        icon: Icon(
                          EvidenceHelper.isImagePath(path)
                              ? Icons.image_outlined
                              : EvidenceHelper.isPdfPath(path)
                              ? Icons.picture_as_pdf_outlined
                              : Icons.attach_file,
                        ),
                        label: Text(
                          'فتح المرفق: ${EvidenceHelper.fileNameFor(path)}',
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            onCreateCorrectiveAction();
          },
          icon: const Icon(Icons.assignment_add, size: 16),
          label: const Text('طلب إجراء تصحيحي'),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
