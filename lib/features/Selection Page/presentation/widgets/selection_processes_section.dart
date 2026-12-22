import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_theme.dart';
import '../cubit/selection_cubit.dart';
import '../cubit/selection_state.dart';
import 'process_grid.dart';

class SelectionProcessesSection extends StatelessWidget {
  final SelectionLoaded state;
  final VoidCallback onStartAudit;

  const SelectionProcessesSection({
    super.key,
    required this.state,
    required this.onStartAudit,
  });

  @override
  Widget build(BuildContext context) {
    final selectedDept = state.selectedDepartment;
    final selectedProc = state.selectedProcess;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'ثانياً: اختر العملية التابعة لـ ',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Flexible(
                child: Text(
                  selectedDept?.name ?? '',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryMaroon,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'حدد العملية للانتقال مباشرة إلى نموذج قائمة الأسئلة (${AppStrings.formCode}).',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ProcessGrid(
            processes: selectedDept?.processes ?? const [],
            selectedProcess: selectedProc,
            lockedProcesses: state.lockedProcesses,
            onSelect: (proc) =>
                context.read<SelectionCubit>().selectProcess(proc),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.goldBadgeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.fact_check_outlined,
                      color: AppColors.goldBadgeText,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الاختيار الحالي للمراجعة',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        selectedDept != null && selectedProc != null
                            ? '${selectedDept.name} — ${selectedProc.name}'
                            : 'يرجى اختيار الإدارة والعملية',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: selectedDept != null && selectedProc != null
                    ? onStartAudit
                    : null,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('الانتقال إلى شاشة قائمة الأسئلة'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
