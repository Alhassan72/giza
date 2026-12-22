import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import 'corrective_action_form_fields.dart';

class CorrectiveActionDetailsSection extends StatelessWidget {
  final TextEditingController descriptionCtrl;
  final TextEditingController requesterNameCtrl;
  final TextEditingController requesterSigCtrl;
  final TextEditingController immediateActionCtrl;
  final TextEditingController rootCauseCtrl;
  final TextEditingController correctiveTakenCtrl;
  final TextEditingController responsibleCtrl;
  final TextEditingController responsibleSigCtrl;
  final TextEditingController expectedDateCtrl;
  final VoidCallback onChanged;

  const CorrectiveActionDetailsSection({
    super.key,
    required this.descriptionCtrl,
    required this.requesterNameCtrl,
    required this.requesterSigCtrl,
    required this.immediateActionCtrl,
    required this.rootCauseCtrl,
    required this.correctiveTakenCtrl,
    required this.responsibleCtrl,
    required this.responsibleSigCtrl,
    required this.expectedDateCtrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CorrectiveActionSectionTitle('2- شرح حالة عدم المطابقة:'),
        const SizedBox(height: 6),
        TextField(
          controller: descriptionCtrl,
          minLines: 3,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'اكتب شرح حالة عدم المطابقة...',
          ),
        ),
        const SizedBox(height: 10),
        CorrectiveActionTextField(
          label: 'إسم صاحب الطلب:',
          controller: requesterNameCtrl,
          onChanged: onChanged,
        ),
        const Divider(height: 28, color: AppColors.border),
        const CorrectiveActionSectionTitle('3- إجراء لحظى :'),
        const SizedBox(height: 6),
        TextField(
          controller: immediateActionCtrl,
          minLines: 2,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل الإجراء اللحظي المتخذ...',
          ),
        ),
        const SizedBox(height: 12),
        const CorrectiveActionSectionTitle('السبب الجذرى للمشكلة:'),
        const SizedBox(height: 6),
        TextField(
          controller: rootCauseCtrl,
          minLines: 2,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل السبب الجذري للمشكلة...',
          ),
        ),
        const Divider(height: 28, color: AppColors.border),
        const CorrectiveActionSectionTitle(
          '4- الإجراء التصحيحي المتخذ لمنع حصول المشكلة مرة أخرى:',
        ),
        const SizedBox(height: 6),
        TextField(
          controller: correctiveTakenCtrl,
          minLines: 3,
          maxLines: null,
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(
            hintText: 'أدخل الإجراء التصحيحي المتخذ...',
          ),
        ),
        const SizedBox(height: 10),
        _responsiveRow([
          CorrectiveActionTextField(
            label: 'الشخص المسئول عن اتخاذ الإجراء:',
            controller: responsibleCtrl,
            onChanged: onChanged,
          ),
          CorrectiveActionDateField(
            label: 'التاريخ المتوقع للتنفيذ:',
            controller: expectedDateCtrl,
            onChanged: onChanged,
          ),
        ]),
      ],
    );
  }

  Widget _responsiveRow(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) const SizedBox(height: 10),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              Expanded(child: children[i]),
              if (i < children.length - 1) const SizedBox(width: 12),
            ],
          ],
        );
      },
    );
  }
}
