import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_feedback.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_document_actions.dart';
import '../../../../core/widgets/date_picker_field.dart';
import '../../../../core/widgets/form_header_card.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import '../cubit/corrective_action_form_cubit.dart';
import '../cubit/corrective_action_form_state.dart';
import 'corrective_action_controllers.dart';
import 'corrective_action_details_section.dart';
import 'corrective_action_followup_section.dart';
import 'corrective_action_sources_section.dart';
import 'corrective_action_top_actions.dart';

class CorrectiveActionBody extends StatefulWidget {
  const CorrectiveActionBody({super.key});

  @override
  State<CorrectiveActionBody> createState() => _CorrectiveActionBodyState();
}

class _CorrectiveActionBodyState extends State<CorrectiveActionBody> {
  final _ctrls = CorrectiveActionControllers();

  @override
  void dispose() {
    _ctrls.dispose();
    super.dispose();
  }

  void _push(CorrectiveActionEntity current) => context
      .read<CorrectiveActionFormCubit>()
      .updateRequest(_ctrls.applyTo(current));

  Future<void> _save() async {
    final cubit = context.read<CorrectiveActionFormCubit>();
    final saved = await cubit.save();
    if (!mounted) return;

    final state = cubit.state;
    final message = state is CorrectiveActionFormLoaded
        ? state.feedbackMessage
        : null;
    if (message != null) {
      if (saved) {
        AppFeedback.showSuccess(context, message);
      } else {
        AppFeedback.showError(context, message);
      }
    }
    if (saved) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CorrectiveActionFormCubit, CorrectiveActionFormState>(
      builder: (context, state) {
        if (state is CorrectiveActionFormLoading ||
            state is CorrectiveActionFormInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CorrectiveActionFormError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as CorrectiveActionFormLoaded;
        _ctrls.hydrateIfNeeded(loaded.request);
        final request = loaded.request;
        final document = PdfDocument(
          title: 'معاينة طلب إجراء تصحيحي (${request.formCode})',
          fileName: 'CAR_${request.requestNumber}_QSE03_F01.pdf',
          buildBytes: () => ArabicPdfService.generateCorrectiveActionPdf(
            request: _ctrls.applyTo(request),
          ),
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CorrectiveActionTopActions(
                      isSaving: loaded.isSaving,
                      onBack: () => Navigator.of(context).pop(),
                      onSave: _save,
                      onPreview: () => document.preview(context),
                      onExportPdf: () => document.export(context),
                      onPrint: () => document.print(),
                    ),
                    const SizedBox(height: 14),
                    const FormHeaderCard(
                      title: 'طلب إجراء تصحيحي',
                      formCode: 'QSE:03 / F: 01',
                      formDate: '18/8/2018',
                      formRetention: 'سنتين',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ctrls.requestNo,
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: 'طلب إجراء تصحيحي رقم (تلقائي)',
                              filled: true,
                              fillColor: AppColors.background,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: DatePickerField(
                            controller: _ctrls.requestDate,
                            label: 'بتاريخ',
                            onChanged: () => _push(request),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28, color: AppColors.border),
                    CorrectiveActionSourcesSection(
                      request: request,
                      internalNoCtrl: _ctrls.internalNo,
                      complaintsNoCtrl: _ctrls.complaintsNo,
                      mgmtNoCtrl: _ctrls.mgmtNo,
                      onUpdate: (u) => context
                          .read<CorrectiveActionFormCubit>()
                          .updateRequest(u),
                    ),
                    const Divider(height: 28, color: AppColors.border),
                    CorrectiveActionDetailsSection(
                      descriptionCtrl: _ctrls.description,
                      requesterNameCtrl: _ctrls.requesterName,
                      requesterSigCtrl: _ctrls.requesterSig,
                      immediateActionCtrl: _ctrls.immediateAction,
                      rootCauseCtrl: _ctrls.rootCause,
                      correctiveTakenCtrl: _ctrls.correctiveTaken,
                      responsibleCtrl: _ctrls.responsiblePerson,
                      responsibleSigCtrl: _ctrls.responsibleSig,
                      expectedDateCtrl: _ctrls.expectedDate,
                      onChanged: () => _push(request),
                    ),
                    const Divider(height: 28, color: AppColors.border),
                    CorrectiveActionFollowupSection(
                      request: request,
                      followupDate1Ctrl: _ctrls.followupDate1,
                      followupDate2Ctrl: _ctrls.followupDate2,
                      completionDateCtrl: _ctrls.completionDate,
                      followupPersonCtrl: _ctrls.followupPerson,
                      evidenceCtrl: _ctrls.evidence,
                      closingDateCtrl: _ctrls.closingDate,
                      managerSigCtrl: _ctrls.managerSig,
                      onUpdate: (u) => context
                          .read<CorrectiveActionFormCubit>()
                          .updateRequest(u),
                      onTextChanged: () => _push(request),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
