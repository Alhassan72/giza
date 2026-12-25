import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Save / preview / export / print buttons shared by document forms.
class DocumentActionButtons extends StatelessWidget {
  final bool isSaving;
  final String saveLabel;
  final VoidCallback? onSave;
  final bool showSaveSpinner;
  final String previewLabel;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;

  /// Extra buttons placed in the same row after the standard document actions.
  final List<Widget> trailing;

  const DocumentActionButtons({
    super.key,
    required this.isSaving,
    required this.saveLabel,
    this.onSave,
    this.showSaveSpinner = false,
    required this.previewLabel,
    required this.onPreview,
    required this.onExportPdf,
    required this.onPrint,
    this.trailing = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        if (onSave != null)
          OutlinedButton.icon(
            onPressed: isSaving ? null : onSave,
            icon: showSaveSpinner && isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined, size: 18),
            label: Text(saveLabel),
            style: _outlinedStyle(
              AppColors.textPrimary,
              AppColors.borderStrong,
            ),
          ),
        OutlinedButton.icon(
          onPressed: onPreview,
          icon: const Icon(Icons.visibility_outlined, size: 18),
          label: Text(previewLabel),
          style: _outlinedStyle(
            AppColors.primaryMaroon,
            AppColors.primaryMaroon,
          ),
        ),
        ElevatedButton.icon(
          onPressed: onExportPdf,
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('تصدير PDF'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.goldAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        OutlinedButton.icon(
          onPressed: onPrint,
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('طباعة'),
          style: _outlinedStyle(AppColors.textPrimary, AppColors.borderStrong),
        ),
        ...trailing,
      ],
    );
  }

  ButtonStyle _outlinedStyle(Color fg, Color border) {
    return OutlinedButton.styleFrom(
      foregroundColor: fg,
      side: BorderSide(color: border),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
