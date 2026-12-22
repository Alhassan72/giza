import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/date_picker_field.dart';

/// Section title used inside the corrective action form.
class CorrectiveActionSectionTitle extends StatelessWidget {
  final String text;

  const CorrectiveActionSectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryMaroon,
      ),
    );
  }
}

/// Labeled date field used inside the corrective action form.
class CorrectiveActionDateField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  const CorrectiveActionDateField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CorrectiveActionFieldLabel(label),
        const SizedBox(height: 5),
        DatePickerField(controller: controller, onChanged: onChanged),
      ],
    );
  }
}

/// Labeled single-line field used inside the corrective action form.
class CorrectiveActionTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? hint;

  const CorrectiveActionTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CorrectiveActionFieldLabel(label),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          onChanged: (_) => onChanged(),
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }
}

class _CorrectiveActionFieldLabel extends StatelessWidget {
  final String label;

  const _CorrectiveActionFieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}
