import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../cubit/selection_cubit.dart';
import '../cubit/selection_state.dart';
import 'department_grid.dart';

class SelectionDepartmentsSection extends StatelessWidget {
  final SelectionLoaded state;

  const SelectionDepartmentsSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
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
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'أولاً: اختر الإدارة المراد مراجعتها',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'عند اختيار الإدارة، تظهر العمليات المعتمدة التابعة لها فقط في القسم التالي.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldBadgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${state.departments.length} إدارة متاحة',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldBadgeText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (q) =>
                context.read<SelectionCubit>().updateSearchQuery(q),
            decoration: const InputDecoration(
              hintText: 'ابحث باسم الإدارة أو العملية...',
              prefixIcon: Icon(Icons.search, size: 20),
              isDense: true,
            ),
          ),
          const SizedBox(height: 16),
          DepartmentGrid(
            departments: state.filteredDepartments,
            selectedDepartment: state.selectedDepartment,
            onSelect: (dept) =>
                context.read<SelectionCubit>().selectDepartment(dept),
          ),
        ],
      ),
    );
  }
}
