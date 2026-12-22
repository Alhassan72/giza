import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

/// Placeholder shown when there are no non-conformity items to list.
class NonConformityEmptyState extends StatelessWidget {
  const NonConformityEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'لا توجد بنود عدم توافق مسجلة حالياً.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
