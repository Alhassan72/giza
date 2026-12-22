import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/labeled_form_fields.dart';

class ReportInputField extends StatelessWidget {
  final double width;
  final String label;
  final String? hint;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final TextDirection? textDirection;
  final Widget? noteWidget;

  const ReportInputField({
    super.key,
    required this.width,
    required this.label,
    this.hint,
    required this.controller,
    required this.onChanged,
    this.textDirection,
    this.noteWidget,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledTextField(
      width: width,
      label: label,
      hint: hint,
      controller: controller,
      onChanged: (_) => onChanged(),
      textDirection: textDirection,
      noteWidget: noteWidget,
    );
  }
}

class ReportDateField extends StatelessWidget {
  final double width;
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final Widget? noteWidget;

  const ReportDateField({
    super.key,
    required this.width,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.noteWidget,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledDateField(
      width: width,
      label: label,
      controller: controller,
      onChanged: onChanged,
      noteWidget: noteWidget,
    );
  }
}

class ReportTextArea extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int minLines;
  final VoidCallback onChanged;
  final Widget? noteWidget;

  const ReportTextArea({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.minLines,
    required this.onChanged,
    this.noteWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledFieldRow(
          label: label,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
          noteWidget: noteWidget,
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          minLines: minLines,
          maxLines: null,
          validator: requiredFieldValidator,
          onChanged: (_) => onChanged(),
          style: const TextStyle(fontSize: 13, height: 1.5),
          decoration: InputDecoration(hintText: hint, alignLabelWithHint: true),
        ),
      ],
    );
  }
}
