import 'package:flutter/material.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/evidence_field.dart';
import '../../../../core/widgets/field_note_button.dart';
import '../../../../shared/entities/question_item_entity.dart';
import 'compliance_toggle_row.dart';

class QuestionCompactCard extends StatefulWidget {
  final QuestionItemEntity item;
  final ValueChanged<QuestionItemEntity> onUpdate;
  final VoidCallback onDelete;
  final bool isManager;
  final Map<String, ReviewNote> notes;
  final void Function(String fieldKey, String fieldLabel, String note)?
  onSaveNote;

  const QuestionCompactCard({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
    this.isManager = false,
    this.notes = const {},
    this.onSaveNote,
  });

  @override
  State<QuestionCompactCard> createState() => _QuestionCompactCardState();
}

class _QuestionCompactCardState extends State<QuestionCompactCard> {
  late final TextEditingController _reqController;
  late final TextEditingController _evidenceController;

  @override
  void initState() {
    super.initState();
    _reqController = TextEditingController(text: widget.item.requirement);
    _evidenceController = TextEditingController(
      text: widget.item.physicalEvidence,
    );
  }

  @override
  void dispose() {
    _reqController.dispose();
    _evidenceController.dispose();
    super.dispose();
  }

  ReviewNotes get _notes => ReviewNotes(
    isManager: widget.isManager,
    notes: widget.notes,
    onSaveNote: widget.onSaveNote,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'البند رقم ${widget.item.itemNumber}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryMaroon,
                ),
              ),
              IconButton(
                onPressed: widget.onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.dangerRed,
                  size: 20,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _reqController,
                  maxLines: null,
                  onChanged: (v) =>
                      widget.onUpdate(widget.item.copyWith(requirement: v)),
                  decoration: const InputDecoration(
                    labelText: 'المتطلبات',
                    isDense: true,
                  ),
                ),
              ),
              _notes.button(
                'item_${widget.item.itemNumber}_requirement',
                'المتطلب - البند ${widget.item.itemNumber}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ComplianceToggleRow(
                  isCompliant: widget.item.isCompliant,
                  onSelect: (value) {
                    widget.onUpdate(
                      widget.item.isCompliant == value
                          ? widget.item.copyWith(clearCompliance: true)
                          : widget.item.copyWith(isCompliant: value),
                    );
                  },
                ),
              ),
              _notes.button(
                'item_${widget.item.itemNumber}_compliance',
                'المطابقة - البند ${widget.item.itemNumber}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: EvidenceField(
                  rawValue: widget.item.physicalEvidence,
                  onChanged: (v) {
                    _evidenceController.text = v;
                    widget.onUpdate(widget.item.copyWith(physicalEvidence: v));
                  },
                ),
              ),
              _notes.button(
                'item_${widget.item.itemNumber}_evidence',
                'الدليل المادي - البند ${widget.item.itemNumber}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
