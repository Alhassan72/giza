import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

/// Top bar of the corrective action form: back button and action buttons.
class CorrectiveActionTopActions extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;

  const CorrectiveActionTopActions({
    super.key,
    required this.isSaving,
    required this.onBack,
    required this.onSave,
    required this.onPreview,
    required this.onExportPdf,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('العودة'),
            ),
            const SizedBox(width: 8),
            const Text(
              'طلب إجراء تصحيحي',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('حفظ الطلب'),
            ),
            OutlinedButton.icon(
              onPressed: onPreview,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('معاينة'),
            ),
            ElevatedButton.icon(
              onPressed: onExportPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('تصدير PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
              ),
            ),
            OutlinedButton.icon(
              onPressed: onPrint,
              icon: const Icon(Icons.print_outlined, size: 18),
              label: const Text('طباعة'),
            ),
          ],
        ),
      ],
    );
  }
}
