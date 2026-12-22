import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../shared/entities/user_entity.dart';
import '../controllers/questions_page_actions.dart';
import '../cubit/questions_cubit.dart';
import '../cubit/questions_state.dart';
import 'questions_checklist_body.dart';
import 'questions_top_bar.dart';

/// Layout of the checklist page: top action bar and the checklist form.
/// Owns the form key and page actions for the lifetime of the form.
class QuestionsPageView extends StatefulWidget {
  final UserEntity user;
  final bool isDesktop;
  final QuestionsLoaded loaded;
  final ValueChanged<SidebarSection> onNavigateSection;
  final OpenAuditReportCallback onOpenAuditReport;

  const QuestionsPageView({
    super.key,
    required this.user,
    required this.isDesktop,
    required this.loaded,
    required this.onNavigateSection,
    required this.onOpenAuditReport,
  });

  @override
  State<QuestionsPageView> createState() => _QuestionsPageViewState();
}

class _QuestionsPageViewState extends State<QuestionsPageView> {
  final _formKey = GlobalKey<FormState>();
  late final _actions = QuestionsPageActions(
    formKey: _formKey,
    user: widget.user,
    onNavigateSection: widget.onNavigateSection,
    onOpenAuditReport: widget.onOpenAuditReport,
  );

  @override
  Widget build(BuildContext context) {
    final loaded = widget.loaded;
    final isRevision = loaded.audit.status == 'تحتاج إعادة نظر';
    return Column(
      children: [
        QuestionsTopBar(
          isDesktop: widget.isDesktop,
          isSaving: loaded.isSaving,
          formCode: loaded.audit.formCode,
          onBack: () => Navigator.of(context).pop(),
          onSave: () => _actions.save(context),
          onRequestRevision: widget.user.isManager
              ? () => _actions.requestRevision(context, loaded)
              : null,
          onResubmitToManager: (!widget.user.isManager && isRevision)
              ? () => _actions.resubmitToManager(context, loaded)
              : null,
          onPreview: () => _actions.previewPdf(context, loaded),
          onExportPdf: () => _actions.exportPdf(context, loaded),
          onPrint: () => _actions.printPdf(context, loaded),
          onNextReport: loaded.isSaving
              ? null
              : () => _actions.goToAuditReport(context, loaded),
        ),
        Expanded(
          child: QuestionsChecklistBody(
            formKey: _formKey,
            loaded: loaded,
            isManager: widget.user.isManager,
            onSaveNote: (key, label, note) =>
                _actions.saveFieldNote(context, loaded, key, label, note),
            onAuditChanged: (audit) =>
                context.read<QuestionsCubit>().updateAuditMetadata(audit),
            onAddItem: () => context.read<QuestionsCubit>().addItem(),
            onUpdateItem: (index, updated) =>
                context.read<QuestionsCubit>().updateItem(index, updated),
            onRemoveItem: (index) =>
                context.read<QuestionsCubit>().removeItem(index),
          ),
        ),
      ],
    );
  }
}
