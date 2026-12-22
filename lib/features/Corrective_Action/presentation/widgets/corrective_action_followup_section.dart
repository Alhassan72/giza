import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/evidence_field.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import 'corrective_action_form_fields.dart';

class CorrectiveActionFollowupSection extends StatelessWidget {
  final CorrectiveActionEntity request;
  final TextEditingController followupDate1Ctrl;
  final TextEditingController followupDate2Ctrl;
  final TextEditingController completionDateCtrl;
  final TextEditingController followupPersonCtrl;
  final TextEditingController evidenceCtrl;
  final TextEditingController closingDateCtrl;
  final TextEditingController managerSigCtrl;
  final ValueChanged<CorrectiveActionEntity> onUpdate;
  final VoidCallback onTextChanged;

  const CorrectiveActionFollowupSection({
    super.key,
    required this.request,
    required this.followupDate1Ctrl,
    required this.followupDate2Ctrl,
    required this.completionDateCtrl,
    required this.followupPersonCtrl,
    required this.evidenceCtrl,
    required this.closingDateCtrl,
    required this.managerSigCtrl,
    required this.onUpdate,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CorrectiveActionSectionTitle('5- متابعة الإجراء التصحيحي:'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: CorrectiveActionDateField(
                label: 'بتاريخ (المتابعة الأولى):',
                controller: followupDate1Ctrl,
                onChanged: onTextChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CorrectiveActionDateField(
                label: 'بتاريخ (المتابعة الثانية):',
                controller: followupDate2Ctrl,
                onChanged: onTextChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children: [
            _radioOption(
              selected: request.followupStatus == 'effective',
              label: 'إنتهى وفعال ومرضى.',
              onTap: () =>
                  onUpdate(request.copyWith(followupStatus: 'effective')),
            ),
            _radioOption(
              selected: request.followupStatus == 'not_effective',
              label: 'لم ينتهى وغير مرضى.',
              onTap: () =>
                  onUpdate(request.copyWith(followupStatus: 'not_effective')),
            ),
            _radioOption(
              selected: request.followupStatus == 'needs_new',
              label: 'يحتاج اجراء جديد.',
              onTap: () =>
                  onUpdate(request.copyWith(followupStatus: 'needs_new')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: CorrectiveActionDateField(
                label: 'تاريخ الإنتهاء من الاجراء:',
                controller: completionDateCtrl,
                onChanged: onTextChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CorrectiveActionTextField(
                label: 'الشخص المسئول عن المتابعة:',
                controller: followupPersonCtrl,
                onChanged: onTextChanged,
              ),
            ),
          ],
        ),
        const Divider(height: 28, color: AppColors.border),
        const CorrectiveActionSectionTitle('6- دليل (أدلة) التأكد من الحل :'),
        const SizedBox(height: 6),
        EvidenceField(
          rawValue: evidenceCtrl.text,
          minLines: 2,
          allowDocuments: true,
          hintText: 'أدخل دليل أو أدلة التأكد من الحل أو أرفق مستند / صورة...',
          onChanged: (v) {
            evidenceCtrl.text = v;
            onTextChanged();
          },
        ),
        const Divider(height: 28, color: AppColors.border),
        const CorrectiveActionSectionTitle('7- رأى مدير النظم المتكاملة:'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 16,
          children: [
            _radioOption(
              selected: request.managerOpinion == 'approved',
              label: 'موافق',
              onTap: () =>
                  onUpdate(request.copyWith(managerOpinion: 'approved')),
            ),
            _radioOption(
              selected: request.managerOpinion == 'rejected',
              label: 'غير موافق',
              onTap: () =>
                  onUpdate(request.copyWith(managerOpinion: 'rejected')),
            ),
            _radioOption(
              selected: request.managerOpinion == 'new_action',
              label: 'إجراء جديد',
              onTap: () =>
                  onUpdate(request.copyWith(managerOpinion: 'new_action')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CorrectiveActionDateField(
          label: 'تاريخ الإغلاق:',
          controller: closingDateCtrl,
          onChanged: onTextChanged,
        ),
      ],
    );
  }

  Widget _radioOption({
    required bool selected,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
              color: selected
                  ? AppColors.primaryMaroon
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
