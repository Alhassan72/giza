import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/sidebar_section.dart';
import '../../../../shared/entities/user_entity.dart';
import '../controllers/audit_report_page_actions.dart';
import '../cubit/audit_report_cubit.dart';
import '../cubit/audit_report_state.dart';
import 'audit_report_breadcrumb.dart';
import 'audit_report_card.dart';
import 'audit_report_controllers.dart';

class AuditReportBody extends StatefulWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final ValueChanged<SidebarSection> onNavigateSection;

  const AuditReportBody({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onNavigateSection,
  });

  @override
  State<AuditReportBody> createState() => _AuditReportBodyState();
}

class _AuditReportBodyState extends State<AuditReportBody> {
  final _formKey = GlobalKey<FormState>();
  final _ctrls = AuditReportControllers();
  late final _actions = AuditReportPageActions(
    formKey: _formKey,
    ctrls: _ctrls,
    user: widget.user,
    onNavigateSection: widget.onNavigateSection,
  );

  @override
  void dispose() {
    _ctrls.dispose();
    super.dispose();
  }

  void _addController(List<TextEditingController> list) {
    setState(() => list.add(TextEditingController()));
    _actions.updateReport(context);
  }

  void _removeController(List<TextEditingController> list, int index) {
    setState(() => list.removeAt(index).dispose());
    _actions.updateReport(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuditReportCubit, AuditReportState>(
      listener: _actions.showFeedback,
      builder: (context, state) {
        if (state is AuditReportLoading || state is AuditReportInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is AuditReportError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as AuditReportLoaded;
        _ctrls.hydrateIfNeeded(loaded.report);
        final isManager = widget.user.isManager;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuditReportBreadcrumb(
                    onBackToQuestions: () => Navigator.of(context).pop(),
                    onBackToHome: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                  const SizedBox(height: 18),
                  AuditReportCard(
                    user: widget.user,
                    loaded: loaded,
                    formKey: _formKey,
                    ctrls: _ctrls,
                    onAddAuditTeamMember: () =>
                        _addController(_ctrls.auditTeam),
                    onRemoveAuditTeamMember: (i) =>
                        _removeController(_ctrls.auditTeam, i),
                    onAddOpeningAttendee: () =>
                        _addController(_ctrls.openingAttendees),
                    onRemoveOpeningAttendee: (i) =>
                        _removeController(_ctrls.openingAttendees, i),
                    onAddClosingAttendee: () =>
                        _addController(_ctrls.closingAttendees),
                    onRemoveClosingAttendee: (i) =>
                        _removeController(_ctrls.closingAttendees, i),
                    onChanged: () => _actions.updateReport(context),
                    onSaveNote: (key, label, note) =>
                        _actions.saveFieldNote(context, key, label, note),
                    onSave: () => _actions.save(context),
                    onPreview: () => _actions.previewPdf(context, loaded),
                    onExportPdf: () => _actions.exportPdf(context, loaded),
                    onPrint: () => _actions.printPdf(context, loaded),
                    onCompleteAudit: () =>
                        _actions.submitForReview(context, loaded),
                    onRequestRevision: isManager
                        ? () => _actions.requestRevision(context, loaded)
                        : null,
                    onApproveAudit: isManager
                        ? () => _actions.approveAudit(context, loaded)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
