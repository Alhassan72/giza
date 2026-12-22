import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/corrective_action_entity.dart';

class CorrectiveActionSourcesSection extends StatelessWidget {
  final CorrectiveActionEntity request;
  final TextEditingController internalNoCtrl;
  final TextEditingController complaintsNoCtrl;
  final TextEditingController mgmtNoCtrl;
  final ValueChanged<CorrectiveActionEntity> onUpdate;

  const CorrectiveActionSourcesSection({
    super.key,
    required this.request,
    required this.internalNoCtrl,
    required this.complaintsNoCtrl,
    required this.mgmtNoCtrl,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '1- مصدر حالة عدم المطابقة:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryMaroon,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 700;
              final rightCol = Column(
                children: [
                  _SourceWithNumber(
                    checked: request.sourceInternalAudit,
                    label: 'المراجعة الداخلية / جهة مانحة للأيزو رقم',
                    controller: internalNoCtrl,
                    onChecked: (v) =>
                        onUpdate(request.copyWith(sourceInternalAudit: v)),
                    onNumberChanged: (v) =>
                        onUpdate(request.copyWith(sourceInternalAuditNo: v)),
                  ),
                  _SourceWithNumber(
                    checked: request.sourceCustomerComplaints,
                    label: 'شكاوى الزبائن رقم',
                    controller: complaintsNoCtrl,
                    onChecked: (v) =>
                        onUpdate(request.copyWith(sourceCustomerComplaints: v)),
                    onNumberChanged: (v) => onUpdate(
                      request.copyWith(sourceCustomerComplaintsNo: v),
                    ),
                  ),
                  _SourceWithNumber(
                    checked: request.sourceManagementReview,
                    label: 'مراجعة الإدارة رقم',
                    controller: mgmtNoCtrl,
                    onChecked: (v) =>
                        onUpdate(request.copyWith(sourceManagementReview: v)),
                    onNumberChanged: (v) =>
                        onUpdate(request.copyWith(sourceManagementReviewNo: v)),
                  ),
                ],
              );

              final leftCol = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _ContinuationLine(label: 'بيئة العمل / البنية الأساسية.'),
                  _ContinuationLine(label: 'المنتجات غير المطابقة.'),
                  _ContinuationLine(label: 'ملاحظات العاملين.'),
                ],
              );

              if (!twoCols) {
                return Column(children: [rightCol, leftCol]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: rightCol),
                  const SizedBox(width: 16),
                  Expanded(child: leftCol),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SourceWithNumber extends StatelessWidget {
  final bool checked;
  final String label;
  final TextEditingController controller;
  final ValueChanged<bool> onChecked;
  final ValueChanged<String> onNumberChanged;

  const _SourceWithNumber({
    required this.checked,
    required this.label,
    required this.controller,
    required this.onChecked,
    required this.onNumberChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Checkbox(
            value: checked,
            activeColor: AppColors.primaryMaroon,
            onChanged: (v) => onChecked(v ?? false),
          ),
          Expanded(
            flex: 3,
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: TextField(
              controller: controller,
              onChanged: onNumberChanged,
              style: const TextStyle(fontSize: 12.5),
              decoration: const InputDecoration(
                hintText: 'رقم...',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinuationLine extends StatelessWidget {
  final String label;

  const _ContinuationLine({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
      ),
    );
  }
}
