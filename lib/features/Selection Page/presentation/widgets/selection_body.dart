import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../cubit/selection_cubit.dart';
import '../cubit/selection_state.dart';
import 'selection_departments_section.dart';
import 'selection_processes_section.dart';

class SelectionBody extends StatelessWidget {
  final void Function(SelectionLoaded state) onStartAudit;

  const SelectionBody({super.key, required this.onStartAudit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectionCubit, SelectionState>(
      builder: (context, state) {
        if (state is SelectionLoading || state is SelectionInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is SelectionError) {
          return Center(child: Text(state.message));
        }

        final loaded = state as SelectionLoaded;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SelectionHeader(),
                  const SizedBox(height: 20),
                  SelectionDepartmentsSection(state: loaded),
                  const SizedBox(height: 20),
                  SelectionProcessesSection(
                    state: loaded,
                    onStartAudit: () => onStartAudit(loaded),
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

class _SelectionHeader extends StatelessWidget {
  const _SelectionHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'لوحة المراجع  ‹  بدء مراجعة جديدة',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.primaryMaroon,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'اختيار الإدارة والعملية',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
