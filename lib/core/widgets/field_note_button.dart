import 'package:flutter/material.dart';

import '../sync/review_workflow_models.dart';
import '../utils/app_theme.dart';

/// Per-field review note icon button.
/// - Managers can add, edit, or delete notes on any field.
/// - Normal users only see the icon when a note exists and can view it read-only.
class FieldNoteButton extends StatelessWidget {
  final bool isManager;
  final ReviewNote? existingNote;
  final String fieldLabel;
  final ValueChanged<String>? onSaveNote;

  const FieldNoteButton({
    super.key,
    required this.isManager,
    required this.existingNote,
    required this.fieldLabel,
    this.onSaveNote,
  });

  @override
  Widget build(BuildContext context) {
    final hasNote =
        existingNote != null && existingNote!.note.trim().isNotEmpty;
    if (!isManager && !hasNote) {
      return const SizedBox.shrink();
    }

    return IconButton(
      onPressed: () => _openDialog(context),
      tooltip: hasNote
          ? (isManager ? 'تعديل ملاحظة المدير' : 'عرض ملاحظة المدير')
          : 'إضافة ملاحظة',
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      padding: const EdgeInsets.all(4),
      icon: Icon(
        hasNote ? Icons.comment : Icons.add_comment_outlined,
        size: 18,
        color: hasNote ? AppColors.dangerRed : AppColors.textMuted,
      ),
    );
  }

  Future<void> _openDialog(BuildContext context) async {
    if (!isManager) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.comment, color: AppColors.dangerRed, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ملاحظة المدير — $fieldLabel',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    existingNote?.note ?? '',
                    style: const TextStyle(fontSize: 13.5, height: 1.5),
                  ),
                ),
                if (existingNote != null &&
                    existingNote!.authorName.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'بواسطة: ${existingNote!.authorName}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      );
      return;
    }

    final ctrl = TextEditingController(text: existingNote?.note ?? '');
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'ملاحظة على: $fieldLabel',
          style: const TextStyle(fontSize: 15),
        ),
        content: SizedBox(
          width: 420,
          child: TextField(
            controller: ctrl,
            minLines: 3,
            maxLines: 6,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'اكتب ملاحظة للمراجع لإعادة النظر في هذا الحقل...',
            ),
          ),
        ),
        actions: [
          if (existingNote != null && existingNote!.note.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(''),
              style: TextButton.styleFrom(foregroundColor: AppColors.dangerRed),
              child: const Text('حذف الملاحظة'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: const Text('حفظ الملاحظة'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (result != null) {
      onSaveNote?.call(result);
    }
  }
}

/// Creates [FieldNoteButton]s bound to a shared notes map and save callback.
class ReviewNotes {
  final bool isManager;
  final Map<String, ReviewNote> notes;
  final void Function(String fieldKey, String fieldLabel, String note)?
  onSaveNote;

  const ReviewNotes({
    required this.isManager,
    this.notes = const {},
    this.onSaveNote,
  });

  Widget button(String fieldKey, String fieldLabel) {
    return FieldNoteButton(
      isManager: isManager,
      existingNote: notes[fieldKey],
      fieldLabel: fieldLabel,
      onSaveNote: onSaveNote == null
          ? null
          : (note) => onSaveNote!(fieldKey, fieldLabel, note),
    );
  }
}
