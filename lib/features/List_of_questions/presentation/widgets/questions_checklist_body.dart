import 'package:flutter/material.dart';

import '../../../../core/widgets/form_header_card.dart';
import '../../../../core/widgets/read_only_banner.dart';
import '../../../../shared/constants/audit_status.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/question_item_entity.dart';
import '../cubit/questions_state.dart';
import 'questions_metadata_card.dart';
import 'questions_table_card.dart';

/// Scrollable checklist form: metadata card plus the questions table.
class QuestionsChecklistBody extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final QuestionsLoaded loaded;
  final bool isManager;
  final void Function(String fieldKey, String fieldLabel, String note)
  onSaveNote;
  final ValueChanged<AuditEntity> onAuditChanged;
  final VoidCallback onAddItem;
  final void Function(int index, QuestionItemEntity updated) onUpdateItem;
  final ValueChanged<int> onRemoveItem;

  const QuestionsChecklistBody({
    super.key,
    required this.formKey,
    required this.loaded,
    required this.isManager,
    required this.onSaveNote,
    required this.onAuditChanged,
    required this.onAddItem,
    required this.onUpdateItem,
    required this.onRemoveItem,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isManager && AuditStatus.isApproved(loaded.audit.status))
                  const ReadOnlyBanner(
                    message:
                        'هذه المراجعة معتمدة ومغلقة — يمكنك استعراضها فقط ولا يمكن التعديل عليها إلا بعد فتحها من المدير.',
                  ),
                const FormHeaderCard(
                  title: 'قائمة الأسئلة للمراجعة الداخلية',
                  formCode: 'QSE:04 / F: 06',
                  formDate: '18/8/2018',
                  formRetention: 'سنه',
                ),
                const SizedBox(height: 16),
                QuestionsMetadataCard(
                  audit: loaded.audit,
                  isManager: isManager,
                  notes: loaded.notes,
                  onSaveNote: onSaveNote,
                  onChanged: onAuditChanged,
                ),
                const SizedBox(height: 16),
                QuestionsTableCard(
                  items: loaded.items,
                  isManager: isManager,
                  notes: loaded.notes,
                  onSaveNote: onSaveNote,
                  onAddItem: onAddItem,
                  onUpdateItem: onUpdateItem,
                  onRemoveItem: onRemoveItem,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
