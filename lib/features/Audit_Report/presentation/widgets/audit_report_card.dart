import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/field_note_button.dart';
import '../../../../core/widgets/form_header_card.dart';
import '../../../../core/widgets/read_only_banner.dart';
import '../../../../shared/constants/audit_status.dart';
import '../../../../shared/entities/user_entity.dart';
import '../cubit/audit_report_state.dart';
import 'audit_report_actions_bar.dart';
import 'audit_report_controllers.dart';
import 'audit_report_fields.dart';
import 'audit_report_metadata_grid.dart';

/// The audit report form card: header, metadata, text areas and action bar.
class AuditReportCard extends StatelessWidget {
  final UserEntity user;
  final AuditReportLoaded loaded;
  final GlobalKey<FormState> formKey;
  final AuditReportControllers ctrls;
  final VoidCallback onAddAuditTeamMember;
  final ValueChanged<int> onRemoveAuditTeamMember;
  final VoidCallback onAddOpeningAttendee;
  final ValueChanged<int> onRemoveOpeningAttendee;
  final VoidCallback onAddClosingAttendee;
  final ValueChanged<int> onRemoveClosingAttendee;
  final VoidCallback onChanged;
  final void Function(String fieldKey, String fieldLabel, String note)
  onSaveNote;
  final VoidCallback onSave;
  final VoidCallback onPreview;
  final VoidCallback onExportPdf;
  final VoidCallback onPrint;
  final VoidCallback onCompleteAudit;
  final VoidCallback? onRequestRevision;
  final VoidCallback? onApproveAudit;

  const AuditReportCard({
    super.key,
    required this.user,
    required this.loaded,
    required this.formKey,
    required this.ctrls,
    required this.onAddAuditTeamMember,
    required this.onRemoveAuditTeamMember,
    required this.onAddOpeningAttendee,
    required this.onRemoveOpeningAttendee,
    required this.onAddClosingAttendee,
    required this.onRemoveClosingAttendee,
    required this.onChanged,
    required this.onSaveNote,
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
    final isManager = user.isManager;
    final isCompleted =
        AuditStatus.isApproved(loaded.audit.status) || loaded.isCompleted;
    final isReadOnly = !isManager && isCompleted;
    final notes = ReviewNotes(
      isManager: isManager,
      notes: loaded.notes,
      onSaveNote: onSaveNote,
    );
    void notifyReadOnly() {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('هذه المراجعة معتمدة ومغلقة (عرض للقراءة فقط).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isReadOnly)
              const ReadOnlyBanner(
                message:
                    'هذه المراجعة معتمدة ومغلقة — يمكنك استعراض التقرير فقط ولا يمكن التعديل عليه إلا بعد فتحها من المدير.',
              ),
            const FormHeaderCard(
              title: 'تقرير مراجعة جودة',
              formCode: 'QSE:04 / F: 10',
              formDate: '18/8/2018',
              formRetention: 'سنتين',
            ),
            const SizedBox(height: 18),
            AbsorbPointer(
              absorbing: isReadOnly,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuditReportMetadataGrid(
              report: loaded.report,
              auditDateCtrl: ctrls.auditDate,
              auditNumberCtrl: ctrls.auditNumber,
              processNameCtrl: ctrls.processName,
              departmentNameCtrl: ctrls.departmentName,
              auditTeamCtrls: ctrls.auditTeam,
              onAddAuditTeamMember: onAddAuditTeamMember,
              onRemoveAuditTeamMember: onRemoveAuditTeamMember,
              openingAttendeeCtrls: ctrls.openingAttendees,
              onAddOpeningAttendee: onAddOpeningAttendee,
              onRemoveOpeningAttendee: onRemoveOpeningAttendee,
              processOwnerCtrl: ctrls.processOwner,
              processOwnerTitleCtrl: ctrls.processOwnerTitle,
              closingAttendeeCtrls: ctrls.closingAttendees,
              onAddClosingAttendee: onAddClosingAttendee,
              onRemoveClosingAttendee: onRemoveClosingAttendee,
              onChanged: onChanged,
              isManager: isManager,
              notes: loaded.notes,
              onSaveNote: onSaveNote,
            ),
            const SizedBox(height: 18),
            ReportTextArea(
              label: 'ملخص المراجعة',
              hint: 'اكتب ملخصاً شاملاً لنتائج المراجعة الداخلية...',
              controller: ctrls.summary,
              minLines: 4,
              onChanged: onChanged,
              noteWidget: notes.button('summary', 'ملخص المراجعة'),
            ),
            const SizedBox(height: 16),
            ReportTextArea(
              label: 'نقاط القوة',
              hint: 'أدخل نقاط القوة المرصودة...',
              controller: ctrls.strengths,
              minLines: 3,
              onChanged: onChanged,
              noteWidget: notes.button('strengths', 'نقاط القوة'),
            ),
            const SizedBox(height: 16),
            ReportTextArea(
              label: 'فرص التحسين / الملاحظات العامة',
              hint: 'أدخل فرص التحسين الممكنة والملاحظات العامة...',
              controller: ctrls.improvement,
              minLines: 3,
              onChanged: onChanged,
              noteWidget: notes.button(
                'improvement',
                'فرص التحسين / الملاحظات العامة',
              ),
            ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 16),
            AuditReportActionsBar(
              isSaving: loaded.isSaving,
              isCompleted: isCompleted,
              isManager: isManager,
              onSave: isReadOnly ? notifyReadOnly : onSave,
              onPreview: onPreview,
              onExportPdf: onExportPdf,
              onPrint: onPrint,
              onCompleteAudit: isReadOnly ? notifyReadOnly : onCompleteAudit,
              onRequestRevision: onRequestRevision,
              onApproveAudit: onApproveAudit,
            ),
          ],
        ),
      ),
    );
  }
}
