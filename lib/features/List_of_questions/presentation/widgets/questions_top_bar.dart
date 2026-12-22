import 'package:flutter/material.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/document_action_buttons.dart';

class QuestionsTopBar extends StatelessWidget {
  final bool isDesktop;
  final bool isSaving;
  final String formCode;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;
  final VoidCallback? onNextReport;
  final VoidCallback? onRequestRevision;
  final VoidCallback? onResubmitToManager;

  const QuestionsTopBar({
    super.key,
    required this.isDesktop,
    required this.isSaving,
    required this.formCode,
    required this.onBack,
    required this.onSave,
    required this.onPreview,
    required this.onExportPdf,
    required this.onPrint,
    required this.onNextReport,
    this.onRequestRevision,
    this.onResubmitToManager,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isDesktop)
                Builder(
                  builder: (ctx) => IconButton(
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                    icon: const Icon(Icons.menu),
                  ),
                ),
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('العودة'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'قائمة الأسئلة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldBadgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  formCode.isEmpty ? AppStrings.formCode : formCode,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldBadgeText,
                  ),
                ),
              ),
            ],
          ),
          DocumentActionButtons(
            isSaving: isSaving,
            saveLabel: 'حفظ',
            showSaveSpinner: true,
            previewLabel: 'معاينة المستند',
            onSave: onSave,
            onPreview: onPreview,
            onExportPdf: onExportPdf,
            onPrint: onPrint,
            trailing: [
              if (onRequestRevision != null)
                ElevatedButton.icon(
                  onPressed: isSaving ? null : onRequestRevision,
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: const Text('إرسال ملاحظات (إعادة النظر)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              if (onResubmitToManager != null)
                ElevatedButton.icon(
                  onPressed: isSaving ? null : onResubmitToManager,
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: const Text('حفظ وإرسال للمدير'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: onNextReport,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('التالي: تقرير المراجعة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMaroon,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
