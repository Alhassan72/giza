import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import 'date_picker_field.dart';

/// Required-field validator shared by the labeled form fields.
String? requiredFieldValidator(String? value) =>
    (value == null || value.trim().isEmpty) ? 'هذا الحقل مطلوب' : null;

/// Label row with an optional trailing widget (typically a note button).
class LabeledFieldRow extends StatelessWidget {
  final String label;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final Widget? noteWidget;

  const LabeledFieldRow({
    super.key,
    required this.label,
    this.fontSize = 12.5,
    this.fontWeight = FontWeight.w600,
    this.color = AppColors.textSecondary,
    this.noteWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: color,
            ),
          ),
        ),
        ?noteWidget,
      ],
    );
  }
}

/// Fixed-width labeled [TextFormField] with optional note button.
class LabeledTextField extends StatelessWidget {
  final double width;
  final String label;
  final double labelFontSize;
  final String? hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextDirection? textDirection;
  final Widget? noteWidget;
  final TextStyle textStyle;

  const LabeledTextField({
    super.key,
    required this.width,
    required this.label,
    this.labelFontSize = 12.5,
    this.hint,
    required this.controller,
    required this.onChanged,
    this.textDirection,
    this.noteWidget,
    this.textStyle = const TextStyle(fontSize: 13),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabeledFieldRow(
            label: label,
            fontSize: labelFontSize,
            noteWidget: noteWidget,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            textDirection: textDirection,
            validator: requiredFieldValidator,
            onChanged: onChanged,
            style: textStyle,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fixed-width labeled [DatePickerField] with optional note button.
class LabeledDateField extends StatelessWidget {
  final double width;
  final String label;
  final double labelFontSize;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final Widget? noteWidget;

  const LabeledDateField({
    super.key,
    required this.width,
    required this.label,
    this.labelFontSize = 12.5,
    required this.controller,
    required this.onChanged,
    this.noteWidget,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabeledFieldRow(
            label: label,
            fontSize: labelFontSize,
            noteWidget: noteWidget,
          ),
          const SizedBox(height: 6),
          DatePickerField(
            controller: controller,
            onChanged: onChanged,
            validator: requiredFieldValidator,
          ),
        ],
      ),
    );
  }
}
