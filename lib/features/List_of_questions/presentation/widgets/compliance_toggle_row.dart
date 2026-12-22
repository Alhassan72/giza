import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

class ComplianceToggleRow extends StatelessWidget {
  final bool? isCompliant;
  final ValueChanged<bool> onSelect;

  const ComplianceToggleRow({
    super.key,
    required this.isCompliant,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ToggleChip(
          label: 'مطابق ✓',
          selected: isCompliant == true,
          activeColor: AppColors.successGreen,
          onTap: () => onSelect(true),
        ),
        const SizedBox(width: 6),
        _ToggleChip(
          label: 'غير مطابق ✗',
          selected: isCompliant == false,
          activeColor: AppColors.dangerRed,
          onTap: () => onSelect(false),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : const Color(0xFFECEFF3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? activeColor : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
