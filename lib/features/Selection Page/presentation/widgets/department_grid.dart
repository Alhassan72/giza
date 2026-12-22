import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../shared/entities/department_entity.dart';

class DepartmentGrid extends StatelessWidget {
  final List<DepartmentEntity> departments;
  final DepartmentEntity? selectedDepartment;
  final ValueChanged<DepartmentEntity> onSelect;

  const DepartmentGrid({
    super.key,
    required this.departments,
    required this.selectedDepartment,
    required this.onSelect,
  });

  static IconData _iconForKey(String key) {
    switch (key) {
      case 'settings':
        return Icons.settings_suggest_outlined;
      case 'factory':
        return Icons.precision_manufacturing_outlined;
      case 'people':
        return Icons.groups_outlined;
      case 'public':
        return Icons.public_outlined;
      case 'storefront':
        return Icons.storefront_outlined;
      case 'calendar':
        return Icons.event_note_outlined;
      case 'build':
        return Icons.build_outlined;
      case 'warehouse':
        return Icons.warehouse_outlined;
      case 'shopping':
        return Icons.shopping_cart_outlined;
      case 'verified':
        return Icons.verified_outlined;
      case 'shipping':
        return Icons.local_shipping_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      case 'checkroom':
        return Icons.checkroom_outlined;
      case 'event':
        return Icons.date_range_outlined;
      case 'handyman':
        return Icons.handyman_outlined;
      case 'precision':
        return Icons.settings_applications_outlined;
      case 'engineering':
        return Icons.engineering_outlined;
      case 'security':
        return Icons.security_outlined;
      case 'directions_car':
        return Icons.directions_car_outlined;
      case 'content_cut':
        return Icons.content_cut_outlined;
      case 'cleaning':
        return Icons.cleaning_services_outlined;
      default:
        return Icons.apartment_outlined;
    }
  }

  String _processCountLabel(int count) {
    if (count == 1) return 'عملية واحدة تابعة';
    if (count == 2) return 'عمليتان تابعتان';
    if (count <= 10) return '$count عمليات تابعة';
    return '$count عملية تابعة';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ResponsiveHelper.departmentCrossAxisCount(
          constraints.maxWidth,
        );
        const spacing = 14.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: departments.map((dept) {
            final isSelected = selectedDepartment?.id == dept.id;
            return SizedBox(
              width: itemWidth,
              child: InkWell(
                onTap: () => onSelect(dept),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryMaroonLight
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryMaroon
                          : AppColors.border,
                      width: isSelected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryMaroon
                                  : AppColors.primaryMaroonLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _iconForKey(dept.iconKey),
                              size: 20,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.primaryMaroon,
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 20,
                            color: isSelected
                                ? AppColors.primaryMaroon
                                : AppColors.borderStrong,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        dept.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: isSelected
                              ? AppColors.primaryMaroon
                              : AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _processCountLabel(dept.processes.length),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
