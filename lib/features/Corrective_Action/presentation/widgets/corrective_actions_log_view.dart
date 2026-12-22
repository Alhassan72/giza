import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/arabic_pdf_service.dart';
import '../../../../core/utils/pdf_document_actions.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../shared/entities/user_entity.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import '../../domain/usecases/create_corrective_action_usecase.dart';
import '../../domain/usecases/save_corrective_action_usecase.dart';
import '../cubit/corrective_action_form_cubit.dart';
import '../cubit/corrective_actions_log_cubit.dart';
import '../cubit/corrective_actions_log_state.dart';
import '../pages/corrective_action_page.dart';
import 'corrective_action_header_card.dart';
import 'corrective_actions_log_filters.dart';
import 'grouped_corrective_actions_list.dart';

class CorrectiveActionsLogView extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;
  final VoidCallback onBackHome;
  final ValueChanged<SidebarSection> onNavigateSection;
  final CreateCorrectiveActionUseCase createCorrectiveActionUseCase;
  final SaveCorrectiveActionUseCase saveCorrectiveActionUseCase;

  const CorrectiveActionsLogView({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onBackHome,
    required this.onNavigateSection,
    required this.createCorrectiveActionUseCase,
    required this.saveCorrectiveActionUseCase,
  });

  Future<void> _openForm(
    BuildContext context, {
    CorrectiveActionEntity? existing,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) {
            final cubit = CorrectiveActionFormCubit(
              createUseCase: createCorrectiveActionUseCase,
              saveUseCase: saveCorrectiveActionUseCase,
            );
            if (existing != null) {
              cubit.loadExisting(existing);
            } else {
              cubit.initNew(
                requesterName: user.fullName,
                requesterUsername: user.username,
              );
            }
            return cubit;
          },
          child: CorrectiveActionPage(
            user: user,
            onLogout: onLogout,
            onNavigateSection: onNavigateSection,
          ),
        ),
      ),
    );
    if (context.mounted) {
      context.read<CorrectiveActionsLogCubit>().loadRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CorrectiveActionsLogCubit, CorrectiveActionsLogState>(
      builder: (context, state) {
        if (state is CorrectiveActionsLogLoading ||
            state is CorrectiveActionsLogInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CorrectiveActionsLogError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as CorrectiveActionsLogLoaded;
        final filtered = loaded.filteredRequests;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1220),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopBar(context, filtered),
                  const SizedBox(height: 16),
                  const CorrectiveActionHeaderCard(
                    title: 'سجل متابعة طلبات الأعمال التصحيحية',
                    subtitle: 'متابعة حالة وتواريخ الإجراءات التصحيحية',
                    formCode: 'QSE:03 / F: 02',
                    dated: '18/8/2018',
                    retention: 'Updated',
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CorrectiveActionsLogFilters(
                          statusFilter: loaded.statusFilter,
                        ),
                        const SizedBox(height: 16),
                        GroupedCorrectiveActionsList(
                          requests: filtered,
                          onOpenRequest: (r) => _openForm(context, existing: r),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    List<CorrectiveActionEntity> filtered,
  ) {
    final document = PdfDocument(
      title: 'معاينة سجل متابعة طلبات الأعمال التصحيحية (QSE:03 / F:02)',
      fileName: 'Corrective_Actions_Log_QSE03_F02.pdf',
      buildBytes: () =>
          ArabicPdfService.generateCorrectiveActionsLogPdf(requests: filtered),
    );

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'سجل متابعة طلبات الأعمال التصحيحية',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('إضافة طلب'),
            ),
            OutlinedButton.icon(
              onPressed: () =>
                  context.read<CorrectiveActionsLogCubit>().loadRequests(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('تحديث السجل'),
            ),
            OutlinedButton.icon(
              onPressed: () => document.preview(context),
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('معاينة'),
            ),
            ElevatedButton.icon(
              onPressed: () => document.export(context),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('تصدير PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => document.print(),
              icon: const Icon(Icons.print_outlined, size: 18),
              label: const Text('طباعة'),
            ),
            TextButton.icon(
              onPressed: onBackHome,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('العودة'),
            ),
          ],
        ),
      ],
    );
  }
}
