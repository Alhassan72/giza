import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Read-only text field that opens a calendar date picker on tap.
class DatePickerField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String? hintText;
  final VoidCallback? onChanged;
  final FormFieldValidator<String>? validator;
  final bool isCompact;
  final InputDecoration? decoration;

  const DatePickerField({
    super.key,
    required this.controller,
    this.label,
    this.hintText,
    this.onChanged,
    this.validator,
    this.isCompact = false,
    this.decoration,
  });

  static DateTime _parseInitialDate(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return DateTime.now();

    final normalized = text.replaceAll('-', '/');
    final parts = normalized.split('/');
    if (parts.length == 3) {
      final a = int.tryParse(parts[0]);
      final b = int.tryParse(parts[1]);
      final c = int.tryParse(parts[2]);
      if (a != null && b != null && c != null) {
        // Handle YYYY/MM/DD vs DD/MM/YYYY
        final year = a > 31 ? a : (c > 31 ? c : DateTime.now().year);
        final month = b.clamp(1, 12);
        final day = (a > 31 ? c : a).clamp(1, 31);
        return DateTime(year, month, day);
      }
    }
    return DateTime.tryParse(text) ?? DateTime.now();
  }

  static Future<void> pickDate(
    BuildContext context, {
    required TextEditingController controller,
    VoidCallback? onChanged,
    bool dayFirst = false,
  }) async {
    final initial = _parseInitialDate(controller.text);
    final first = DateTime(2000);
    final last = DateTime(2100);
    final clampedInitial = initial.isBefore(first)
        ? first
        : (initial.isAfter(last) ? last : initial);

    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: first,
      lastDate: last,
      locale: const Locale('ar'),
    );

    if (picked != null) {
      final y = picked.year.toString();
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      controller.text = dayFirst ? '$d/$m/$y' : '$y/$m/$d';
      onChanged?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      readOnly: true,
      validator: validator,
      textDirection: TextDirection.ltr,
      onTap: () =>
          pickDate(context, controller: controller, onChanged: onChanged),
      style: TextStyle(
        fontSize: isCompact ? 11.5 : 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration:
          decoration ??
          InputDecoration(
            labelText: label,
            hintText: hintText ?? 'اختر التاريخ',
            isDense: true,
            suffixIcon: Icon(
              Icons.calendar_today_outlined,
              size: isCompact ? 14 : 17,
              color: AppColors.primaryMaroon,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isCompact ? 8 : 12,
              vertical: isCompact ? 6 : 11,
            ),
          ),
    );

    return field;
  }
}
