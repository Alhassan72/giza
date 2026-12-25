import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../core/utils/app_feedback.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_document_actions.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/user_entity.dart';
import '../cubit/questions_cubit.dart';
import '../cubit/questions_state.dart';

typedef OpenAuditReportCallback = Future<void> Function(
  AuditEntity audit,
  int nonConformitiesCount,
);

/// Handles validation, persistence, workflow and PDF actions for the
/// checklist page so the page widget stays focused on composition.
class QuestionsPageActions {
  final GlobalKey<FormState> formKey;
  final UserEntity user;
  final ValueChanged<SidebarSection> onNavigateSection;
  final OpenAuditReportCallback onOpenAuditReport;

  const QuestionsPageActions({
    required this.formKey,
    required this.user,
    required this.onNavigateSection,
    required this.onOpenAuditReport,
  });

  static void showFeedback(BuildContext context, QuestionsState state) {
    if (state is QuestionsLoaded) {
      AppFeedback.showResult(
        context,
        message: state.feedbackMessage,
        isError: state.isFeedbackError,
      );
    }
  }

  bool validateForm(BuildContext context, QuestionsLoaded loaded) {
    final validFields = formKey.currentState?.validate() ?? false;
    if (!validFields) {
      AppFeedback.showError(
        context,
        'يرجى استكمال جميع الحقول المطلوبة في البيانات الأساسية',
      );
      return false;
    }
    final hasQuestion =
        loaded.items.isNotEmpty &&
        loaded.items.any((item) => item.requirement.trim().isNotEmpty);
    if (!hasQuestion) {
      AppFeedback.showError(
        context,
        'يجب إضافة سؤال واحد على الأقل في قائمة الأسئلة',
      );
      return false;
    }
    return true;
  }

  Future<void> save(BuildContext context) async {
    final cubit = context.read<QuestionsCubit>();
    final current = cubit.state;
    if (current is! QuestionsLoaded || current.isSaving) return;
    if (!validateForm(context, current)) return;
    await cubit.save();
  }

  Future<void> saveFieldNote(
    BuildContext context,
    QuestionsLoaded loaded,
    String fieldKey,
    String fieldLabel,
    String note,
  ) async {
    if (loaded.isSaving) return;
    if (loaded.audit.id == null && !validateForm(context, loaded)) return;
    await context.read<QuestionsCubit>().saveFieldNote(
      fieldKey: fieldKey,
      fieldLabel: fieldLabel,
      note: note,
      authorName: user.fullName,
    );
  }

  Future<void> requestRevision(
    BuildContext context,
    QuestionsLoaded loaded,
  ) async {
    if (loaded.isSaving || !validateForm(context, loaded)) return;
    final ok = await context.read<QuestionsCubit>().requestRevision(
      managerName: user.fullName,
    );
    if (!ok || !context.mounted) return;
    AppFeedback.showSuccess(
      context,
      'تم إرسال ملاحظات إعادة النظر للمراجع بنجاح',
    );
    Navigator.of(context).pop();
  }

  Future<void> resubmitToManager(
    BuildContext context,
    QuestionsLoaded loaded,
  ) async {
    if (loaded.isSaving || !validateForm(context, loaded)) return;
    final ok = await context.read<QuestionsCubit>().resubmitToManager(
      senderName: user.fullName,
    );
    if (!ok || !context.mounted) return;
    AppFeedback.showSuccess(context, 'تم حفظ التعديلات وإرسال المراجعة للمدير');
    onNavigateSection(SidebarSection.home);
  }

  Future<void> goToAuditReport(
    BuildContext context,
    QuestionsLoaded loaded, {
    bool readOnly = false,
  }) async {
    if (loaded.isSaving) return;
    final cubit = context.read<QuestionsCubit>();
    final shouldSave = !readOnly && cubit.hasUnsavedChanges;
    if (shouldSave) {
      if (!validateForm(context, loaded)) return;
      final saved = await cubit.save(keepBusy: true);
      if (!saved || !context.mounted) return;
    }
    final latest = cubit.state;
    if (latest is! QuestionsLoaded) return;

    try {
      final nonConformities = latest.items
          .where((item) => item.isCompliant == false)
          .length;
      await onOpenAuditReport(latest.audit, nonConformities);
    } finally {
      if (shouldSave &&
          context.mounted &&
          latest.audit.id != null &&
          !cubit.isClosed) {
        await cubit.loadExistingAudit(latest.audit.id!);
      } else if (!cubit.isClosed) {
        cubit.setBusy(false);
      }
    }
  }

  void previewPdf(BuildContext context, QuestionsLoaded loaded) {
    if (!validateForm(context, loaded)) return;
    _document(loaded).preview(context);
  }

  void exportPdf(BuildContext context, QuestionsLoaded loaded) {
    if (!validateForm(context, loaded)) return;
    _document(loaded).export(context);
  }

  void printPdf(BuildContext context, QuestionsLoaded loaded) {
    if (!validateForm(context, loaded)) return;
    _document(loaded).print();
  }

  PdfDocument _document(QuestionsLoaded loaded) {
    final audit = loaded.audit;
    final items = loaded.items;
    return PdfDocument(
      title: 'معاينة وطباعة قائمة الأسئلة (${audit.formCode})',
      fileName: pdfFileName(loaded),
      buildBytes: () =>
          ArabicPdfService.generateChecklistPdf(audit: audit, items: items),
    );
  }

  String pdfFileName(QuestionsLoaded loaded) =>
      '${loaded.audit.auditNumber}_QSE04_F06.pdf';
}
