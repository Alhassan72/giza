import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_document_actions.dart';
import '../../../../shared/entities/user_entity.dart';
import '../cubit/audit_report_cubit.dart';
import '../cubit/audit_report_state.dart';
import '../widgets/audit_report_controllers.dart';

/// Handles validation, persistence, workflow and PDF actions for the audit
/// report body so the widget stays focused on layout.
class AuditReportPageActions {
  final GlobalKey<FormState> formKey;
  final AuditReportControllers ctrls;
  final UserEntity user;
  final ValueChanged<SidebarSection> onNavigateSection;

  const AuditReportPageActions({
    required this.formKey,
    required this.ctrls,
    required this.user,
    required this.onNavigateSection,
  });

  void showFeedback(BuildContext context, AuditReportState state) {
    if (state is AuditReportLoaded) {
      AppFeedback.showResult(
        context,
        message: state.feedbackMessage,
        isError: state.isFeedbackError,
      );
    }
  }

  bool validate(BuildContext context) {
    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) {
      AppFeedback.showError(
        context,
        'يرجى استكمال جميع الحقول المطلوبة في التقرير',
      );
      return false;
    }
    return true;
  }

  void updateReport(BuildContext context) {
    final cubit = context.read<AuditReportCubit>();
    final current = cubit.state;
    if (current is! AuditReportLoaded) return;
    cubit.updateReport(ctrls.applyTo(current.report));
  }

  Future<void> save(BuildContext context) async {
    final cubit = context.read<AuditReportCubit>();
    final current = cubit.state;
    if (current is! AuditReportLoaded || current.isSaving) return;
    if (!validate(context)) return;
    await cubit.save();
  }

  Future<void> saveFieldNote(
    BuildContext context,
    String fieldKey,
    String fieldLabel,
    String note,
  ) async {
    await context.read<AuditReportCubit>().saveFieldNote(
      fieldKey: fieldKey,
      fieldLabel: fieldLabel,
      note: note,
      authorName: user.fullName,
    );
  }

  Future<void> submitForReview(
    BuildContext context,
    AuditReportLoaded loaded,
  ) async {
    if (loaded.isSaving || !validate(context)) return;
    final ok = await context.read<AuditReportCubit>().submitForReview(
      senderName: user.fullName,
    );
    if (!ok || !context.mounted) return;
    AppFeedback.showSuccess(
      context,
      'تم حفظ التقرير وإرسال المراجعة للمدير بنجاح',
    );
    onNavigateSection(SidebarSection.home);
  }

  Future<void> requestRevision(
    BuildContext context,
    AuditReportLoaded loaded,
  ) async {
    if (loaded.isSaving) return;
    final ok = await context.read<AuditReportCubit>().requestRevision(
      managerName: user.fullName,
    );
    if (!ok || !context.mounted) return;
    AppFeedback.showSuccess(
      context,
      'تم إرسال ملاحظات إعادة النظر للمراجع بنجاح',
    );
    onNavigateSection(SidebarSection.home);
  }

  Future<void> approveAudit(
    BuildContext context,
    AuditReportLoaded loaded,
  ) async {
    if (loaded.isSaving || !validate(context)) return;
    final ok = await context.read<AuditReportCubit>().approveAudit(
      managerName: user.fullName,
    );
    if (!ok || !context.mounted) return;
    AppFeedback.showSuccess(
      context,
      'تمت الموافقة على المراجعة وإغلاقها بنجاح',
    );
    onNavigateSection(SidebarSection.home);
  }

  void previewPdf(BuildContext context, AuditReportLoaded loaded) {
    if (!validate(context)) return;
    _document(loaded).preview(context);
  }

  void exportPdf(BuildContext context, AuditReportLoaded loaded) {
    if (!validate(context)) return;
    _document(loaded).export(context);
  }

  void printPdf(BuildContext context, AuditReportLoaded loaded) {
    if (!validate(context)) return;
    _document(loaded).print();
  }

  PdfDocument _document(AuditReportLoaded loaded) {
    final report = ctrls.applyTo(loaded.report);
    return PdfDocument(
      title: 'معاينة تقرير مراجعة الجودة (${report.formCode})',
      fileName: pdfFileName(loaded),
      buildBytes: () => ArabicPdfService.generateAuditReportPdf(
        audit: loaded.audit,
        report: report,
      ),
    );
  }

  String pdfFileName(AuditReportLoaded loaded) =>
      '${loaded.audit.auditNumber}_QSE04_F10.pdf';
}
