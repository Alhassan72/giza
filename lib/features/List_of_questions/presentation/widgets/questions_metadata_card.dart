import 'package:flutter/material.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/field_note_button.dart';
import '../../../../core/widgets/labeled_form_fields.dart';
import '../../../../shared/entities/audit_entity.dart';

class QuestionsMetadataCard extends StatefulWidget {
  final AuditEntity audit;
  final ValueChanged<AuditEntity> onChanged;
  final bool isManager;
  final Map<String, ReviewNote> notes;
  final void Function(String fieldKey, String fieldLabel, String note)?
  onSaveNote;

  const QuestionsMetadataCard({
    super.key,
    required this.audit,
    required this.onChanged,
    this.isManager = false,
    this.notes = const {},
    this.onSaveNote,
  });

  @override
  State<QuestionsMetadataCard> createState() => _QuestionsMetadataCardState();
}

class _QuestionsMetadataCardState extends State<QuestionsMetadataCard> {
  late final TextEditingController _auditNumberController;
  late final TextEditingController _plannedDateController;
  late final TextEditingController _auditorNameController;
  late final TextEditingController _processNameController;
  late final TextEditingController _processCodeController;
  late final TextEditingController _departmentNameController;
  late final TextEditingController _auditeeNameController;
  late final TextEditingController _actualDateController;

  @override
  void initState() {
    super.initState();
    _auditNumberController = TextEditingController(
      text: widget.audit.auditNumber,
    );
    _plannedDateController = TextEditingController(
      text: widget.audit.plannedDate,
    );
    _auditorNameController = TextEditingController(
      text: widget.audit.auditorName,
    );
    _processNameController = TextEditingController(
      text: widget.audit.processName,
    );
    _processCodeController = TextEditingController(
      text: widget.audit.processCode,
    );
    _departmentNameController = TextEditingController(
      text: widget.audit.departmentName,
    );
    _auditeeNameController = TextEditingController(
      text: widget.audit.auditeeName,
    );
    _actualDateController = TextEditingController(
      text: widget.audit.actualDate,
    );
  }

  @override
  void didUpdateWidget(covariant QuestionsMetadataCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audit.id != widget.audit.id) {
      _auditNumberController.text = widget.audit.auditNumber;
      _plannedDateController.text = widget.audit.plannedDate;
      _auditorNameController.text = widget.audit.auditorName;
      _processNameController.text = widget.audit.processName;
      _processCodeController.text = widget.audit.processCode;
      _departmentNameController.text = widget.audit.departmentName;
      _auditeeNameController.text = widget.audit.auditeeName;
      _actualDateController.text = widget.audit.actualDate;
    }
  }

  @override
  void dispose() {
    _auditNumberController.dispose();
    _plannedDateController.dispose();
    _auditorNameController.dispose();
    _processNameController.dispose();
    _processCodeController.dispose();
    _departmentNameController.dispose();
    _auditeeNameController.dispose();
    _actualDateController.dispose();
    super.dispose();
  }

  ReviewNotes get _notes => ReviewNotes(
    isManager: widget.isManager,
    notes: widget.notes,
    onSaveNote: widget.onSaveNote,
  );

  void _emitUpdate() {
    widget.onChanged(
      widget.audit.copyWith(
        auditNumber: _auditNumberController.text,
        plannedDate: _plannedDateController.text,
        auditorName: _auditorNameController.text,
        processName: _processNameController.text,
        processCode: _processCodeController.text,
        departmentName: _departmentNameController.text,
        auditeeName: _auditeeNameController.text,
        actualDate: _actualDateController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const fieldTextStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900
              ? 3
              : (constraints.maxWidth >= 560 ? 2 : 1);
          const spacing = 14.0;
          final fieldWidth =
              (constraints.maxWidth - (spacing * (columns - 1))) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: 12,
            children: [
              LabeledTextField(
                width: fieldWidth,
                label: 'رقم المراجعة',
                labelFontSize: 12,
                controller: _auditNumberController,
                textStyle: fieldTextStyle,
                onChanged: (_) => _emitUpdate(),
                noteWidget: _notes.button('audit_number', 'رقم المراجعة'),
              ),
              LabeledDateField(
                width: fieldWidth,
                label: 'التاريخ المخطط',
                labelFontSize: 12,
                controller: _plannedDateController,
                onChanged: _emitUpdate,
                noteWidget: _notes.button('planned_date', 'التاريخ المخطط'),
              ),
              LabeledTextField(
                width: fieldWidth,
                label: 'اسم المراجع',
                labelFontSize: 12,
                controller: _auditorNameController,
                textStyle: fieldTextStyle,
                onChanged: (_) => _emitUpdate(),
                noteWidget: _notes.button('auditor_name', 'اسم المراجع'),
              ),
              LabeledTextField(
                width: fieldWidth,
                label: 'اسم العملية',
                labelFontSize: 12,
                controller: _processNameController,
                textStyle: fieldTextStyle,
                onChanged: (_) => _emitUpdate(),
                noteWidget: _notes.button('process_name', 'اسم العملية'),
              ),
              LabeledTextField(
                width: fieldWidth,
                label: 'الكود',
                labelFontSize: 12,
                controller: _processCodeController,
                textStyle: fieldTextStyle,
                textDirection: TextDirection.ltr,
                onChanged: (_) => _emitUpdate(),
                noteWidget: _notes.button('process_code', 'الكود'),
              ),
              LabeledTextField(
                width: fieldWidth,
                label: 'الجهة المراجع عليها',
                labelFontSize: 12,
                controller: _departmentNameController,
                textStyle: fieldTextStyle,
                onChanged: (_) => _emitUpdate(),
                noteWidget: _notes.button(
                  'department_name',
                  'الجهة المراجع عليها',
                ),
              ),
              LabeledTextField(
                width: fieldWidth,
                label: 'اسم المراجع عليه',
                labelFontSize: 12,
                hint: 'أدخل اسم المسؤول الذي تمت مراجعته',
                controller: _auditeeNameController,
                textStyle: fieldTextStyle,
                onChanged: (_) => _emitUpdate(),
                noteWidget: _notes.button('auditee_name', 'اسم المراجع عليه'),
              ),
              LabeledDateField(
                width: fieldWidth,
                label: 'التاريخ الفعلي للمراجعة',
                labelFontSize: 12,
                controller: _actualDateController,
                onChanged: _emitUpdate,
                noteWidget: _notes.button(
                  'actual_date',
                  'التاريخ الفعلي للمراجعة',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
