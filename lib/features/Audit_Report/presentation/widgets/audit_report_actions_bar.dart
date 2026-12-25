import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/document_action_buttons.dart';

class AuditReportActionsBar extends StatelessWidget {
  final bool isSaving;
  final bool isCompleted;
  final bool isManager;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;
  final VoidCallback onCompleteAudit;
  final VoidCallback? onRequestRevision;
  final VoidCallback? onApproveAudit;

  const AuditReportActionsBar({
    super.key,
    required this.isSaving,
    required this.isCompleted,
    this.isManager = false,
    required this.onSave,
    required this.onPreview,
    required this.onExportPdf,
    required this.onPrint,
    required this.onCompleteAudit,
    this.onRequestRevision,
    this.onApproveAudit,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DocumentActionButtons(
          isSaving: isSaving,
          saveLabel: 'حفظ التقرير',
          previewLabel: 'معاينة التقرير',
          onSave: onSave,
          onPreview: onPreview,
          onExportPdf: onExportPdf,
          onPrint: onPrint,
        ),
        if (isManager)
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              if (onRequestRevision != null)
                ElevatedButton.icon(
                  onPressed: isSaving ? null : onRequestRevision,
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: const Text('إرسال ملاحظات (إعادة النظر)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                  ),
                ),
              if (onApproveAudit != null)
                ElevatedButton.icon(
                  onPressed: isSaving ? null : onApproveAudit,
                  icon: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.verified_outlined, size: 18),
                  label: Text(
                    isCompleted ? 'تمت الموافقة ✓' : 'موافقة وإغلاق المراجعة',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                  ),
                ),
            ],
          )
        else
          ElevatedButton.icon(
            onPressed: (isSaving || isCompleted) ? null : onCompleteAudit,
            icon: isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    isCompleted ? Icons.lock_outline : Icons.send_outlined,
                    size: 18,
                  ),
            label: Text(
              isCompleted
                  ? 'معتمدة ومغلقة (للقراءة فقط)'
                  : isSaving
                  ? 'جاري الحفظ والإرسال...'
                  : 'حفظ وإرسال للمدير',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryMaroon,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            ),
          ),
      ],
    );
  }
}
