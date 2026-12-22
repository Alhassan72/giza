import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';

class ClosingAttendeesEditor extends StatelessWidget {
  final String title;
  final String addLabel;
  final String itemHintPrefix;
  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;

  const ClosingAttendeesEditor({
    super.key,
    this.title = 'الحاضرين للجلسة الختامية',
    this.addLabel = 'إضافة حاضر',
    this.itemHintPrefix = 'اسم الحاضر رقم',
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 17),
                label: Text(addLabel),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryMaroon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < controllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}-',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryMaroon,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: controllers[i],
                      validator: i == 0
                          ? (v) => (v == null || v.trim().isEmpty)
                                ? 'هذا الحقل مطلوب'
                                : null
                          : null,
                      onChanged: (_) => onChanged(),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: '$itemHintPrefix ${i + 1}...',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  if (controllers.length > 1)
                    IconButton(
                      onPressed: () => onRemove(i),
                      tooltip: 'حذف',
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.dangerRed,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
