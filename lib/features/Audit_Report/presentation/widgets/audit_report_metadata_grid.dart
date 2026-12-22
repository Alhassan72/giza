import 'package:flutter/material.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/field_note_button.dart';
import '../../../../shared/entities/audit_report_entity.dart';
import 'audit_report_fields.dart';
import 'closing_attendees_editor.dart';

class AuditReportMetadataGrid extends StatelessWidget {
  final AuditReportEntity report;
  final TextEditingController auditDateCtrl;
  final TextEditingController auditNumberCtrl;
  final TextEditingController processNameCtrl;
  final TextEditingController departmentNameCtrl;
  final List<TextEditingController> auditTeamCtrls;
  final VoidCallback onAddAuditTeamMember;
  final ValueChanged<int> onRemoveAuditTeamMember;
  final List<TextEditingController> openingAttendeeCtrls;
  final VoidCallback onAddOpeningAttendee;
  final ValueChanged<int> onRemoveOpeningAttendee;
  final TextEditingController processOwnerCtrl;
  final TextEditingController processOwnerTitleCtrl;
  final List<TextEditingController> closingAttendeeCtrls;
  final VoidCallback onAddClosingAttendee;
  final ValueChanged<int> onRemoveClosingAttendee;
  final VoidCallback onChanged;
  final bool isManager;
  final Map<String, ReviewNote> notes;
  final void Function(String fieldKey, String fieldLabel, String note)?
  onSaveNote;

  const AuditReportMetadataGrid({
    super.key,
    required this.report,
    required this.auditDateCtrl,
    required this.auditNumberCtrl,
    required this.processNameCtrl,
    required this.departmentNameCtrl,
    required this.auditTeamCtrls,
    required this.onAddAuditTeamMember,
    required this.onRemoveAuditTeamMember,
    required this.openingAttendeeCtrls,
    required this.onAddOpeningAttendee,
    required this.onRemoveOpeningAttendee,
    required this.processOwnerCtrl,
    required this.processOwnerTitleCtrl,
    required this.closingAttendeeCtrls,
    required this.onAddClosingAttendee,
    required this.onRemoveClosingAttendee,
    required this.onChanged,
    this.isManager = false,
    this.notes = const {},
    this.onSaveNote,
  });

  ReviewNotes get _notes =>
      ReviewNotes(isManager: isManager, notes: notes, onSaveNote: onSaveNote);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 700;
        final colWidth = twoCols
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            ReportDateField(
              width: colWidth,
              label: 'تاريخ المراجعة',
              controller: auditDateCtrl,
              onChanged: onChanged,
              noteWidget: _notes.button('audit_date', 'تاريخ المراجعة'),
            ),
            ReportInputField(
              width: colWidth,
              label: 'رقم المراجعة',
              hint: 'I.A /  / ',
              controller: auditNumberCtrl,
              textDirection: TextDirection.ltr,
              onChanged: onChanged,
              noteWidget: _notes.button('audit_number', 'رقم المراجعة'),
            ),
            ReportInputField(
              width: colWidth,
              label: 'اسم العمليات المراجع عليها',
              controller: processNameCtrl,
              onChanged: onChanged,
              noteWidget: _notes.button(
                'process_name',
                'اسم العمليات المراجع عليها',
              ),
            ),
            ReportInputField(
              width: colWidth,
              label: 'الإدارة / القسم',
              controller: departmentNameCtrl,
              onChanged: onChanged,
              noteWidget: _notes.button('department_name', 'الإدارة / القسم'),
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClosingAttendeesEditor(
                      title: 'فريق المراجعة',
                      addLabel: 'إضافة عضو',
                      itemHintPrefix: 'اسم عضو الفريق رقم',
                      controllers: auditTeamCtrls,
                      onAdd: onAddAuditTeamMember,
                      onRemove: onRemoveAuditTeamMember,
                      onChanged: onChanged,
                    ),
                  ),
                  _notes.button('audit_team', 'فريق المراجعة'),
                ],
              ),
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClosingAttendeesEditor(
                      title: 'الحاضرين للجلسة الافتتاحية',
                      addLabel: 'إضافة حاضر',
                      itemHintPrefix: 'اسم الحاضر رقم',
                      controllers: openingAttendeeCtrls,
                      onAdd: onAddOpeningAttendee,
                      onRemove: onRemoveOpeningAttendee,
                      onChanged: onChanged,
                    ),
                  ),
                  _notes.button(
                    'opening_attendees',
                    'الحاضرين للجلسة الافتتاحية',
                  ),
                ],
              ),
            ),
            ReportInputField(
              width: colWidth,
              label: 'مسؤول العملية',
              controller: processOwnerCtrl,
              onChanged: onChanged,
              noteWidget: _notes.button('process_owner', 'مسؤول العملية'),
            ),
            ReportInputField(
              width: colWidth,
              label: 'الوظيفة',
              hint: 'مثال: مدير الإنتاج / منسق الجودة',
              controller: processOwnerTitleCtrl,
              onChanged: onChanged,
              noteWidget: _notes.button('process_owner_title', 'الوظيفة'),
            ),
            _NonConformitiesBadge(
              width: colWidth,
              count: report.nonConformitiesCount,
            ),
            SizedBox(
              width: constraints.maxWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClosingAttendeesEditor(
                      title: 'الحاضرين للجلسة الختامية',
                      addLabel: 'إضافة حاضر',
                      itemHintPrefix: 'اسم الحاضر رقم',
                      controllers: closingAttendeeCtrls,
                      onAdd: onAddClosingAttendee,
                      onRemove: onRemoveClosingAttendee,
                      onChanged: onChanged,
                    ),
                  ),
                  _notes.button(
                    'closing_attendees',
                    'الحاضرين للجلسة الختامية',
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NonConformitiesBadge extends StatelessWidget {
  final double width;
  final int count;

  const _NonConformitiesBadge({required this.width, required this.count});

  @override
  Widget build(BuildContext context) {
    final hasIssues = count > 0;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'عدد حالات عدم المطابقة المسجلة',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 72,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasIssues
                      ? AppColors.dangerRedBg
                      : AppColors.successGreenBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        (hasIssues
                                ? AppColors.dangerRed
                                : AppColors.successGreen)
                            .withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: hasIssues
                        ? AppColors.dangerRed
                        : AppColors.successGreen,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'مرتبطة تلقائياً ببنود قائمة الأسئلة',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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
