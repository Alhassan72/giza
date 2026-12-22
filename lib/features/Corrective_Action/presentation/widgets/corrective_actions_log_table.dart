import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../shared/entities/corrective_action_entity.dart';

class CorrectiveActionsLogTable extends StatelessWidget {
  final List<CorrectiveActionEntity> requests;
  final ValueChanged<CorrectiveActionEntity> onOpenRequest;

  const CorrectiveActionsLogTable({
    super.key,
    required this.requests,
    required this.onOpenRequest,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(
          child: Text(
            'لا توجد طلبات أعمال تصحيحية مسجلة حتى الآن.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return AppDataTable(
      columnSpacing: 12,
      headingRowHeight: 46,
      dataRowMinHeight: 50,
      dataRowMaxHeight: 70,
      columns: const [
        DataColumn(label: Text('رقم الطلب', style: _headerStyle)),
        DataColumn(label: Text('تاريخ الطلب', style: _headerStyle)),
        DataColumn(label: Text('ملخص الموضوع', style: _headerStyle)),
        DataColumn(label: Text('مسؤول الحل', style: _headerStyle)),
        DataColumn(label: Text('التاريخ المخطط', style: _headerStyle)),
        DataColumn(label: Text('المتابعة الأولى', style: _headerStyle)),
        DataColumn(label: Text('المتابعة الثانية', style: _headerStyle)),
        DataColumn(label: Text('تاريخ الغلق', style: _headerStyle)),
        DataColumn(label: Text('ملاحظات', style: _headerStyle)),
        DataColumn(label: Text('عرض / تعديل', style: _headerStyle)),
      ],
      rows: requests.map((r) => _buildRow(r)).toList(),
    );
  }

  DataRow _buildRow(CorrectiveActionEntity r) {
    final closed = r.isClosed;
    return DataRow(
      cells: [
        DataCell(
          Text(
            r.requestNumber,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: AppColors.primaryMaroon,
            ),
          ),
        ),
        DataCell(Text(r.requestDate, style: _cellStyle)),
        DataCell(
          SizedBox(
            width: 155,
            child: Text(
              r.nonConformityDescription.isEmpty
                  ? '—'
                  : r.nonConformityDescription,
              style: _cellStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          Text(
            r.responsiblePerson.isEmpty ? '—' : r.responsiblePerson,
            style: _cellStyle,
          ),
        ),
        DataCell(
          Text(
            r.expectedDate.isEmpty ? '—' : r.expectedDate,
            style: _cellStyle,
          ),
        ),
        DataCell(
          Text(
            r.followupDate1.isEmpty ? '—' : r.followupDate1,
            style: _cellStyle,
          ),
        ),
        DataCell(
          Text(
            r.followupDate2.isEmpty ? '—' : r.followupDate2,
            style: _cellStyle,
          ),
        ),
        DataCell(
          Text(r.closingDate.isEmpty ? '—' : r.closingDate, style: _cellStyle),
        ),
        DataCell(
          StatusBadge(
            label: closed ? 'مغلق' : 'مفتوح',
            positive: closed,
            horizontalPadding: 10,
          ),
        ),
        DataCell(
          closed
              ? OutlinedButton(
                  onPressed: () => onOpenRequest(r),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  child: const Text(
                    'عرض التفاصيل',
                    style: TextStyle(fontSize: 12),
                  ),
                )
              : ElevatedButton(
                  onPressed: () => onOpenRequest(r),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'فتح الطلب',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
        ),
      ],
    );
  }

  static const _headerStyle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 12,
    color: AppColors.textPrimary,
  );

  static const _cellStyle = TextStyle(
    fontSize: 12,
    color: AppColors.textPrimary,
  );
}
