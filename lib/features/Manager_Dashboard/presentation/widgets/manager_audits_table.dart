import 'package:flutter/material.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../shared/constants/audit_status.dart';

class ManagerAuditsTable extends StatelessWidget {
  final List<ServerAuditSummary> items;
  final ValueChanged<String>? onOpenAuditNumber;
  final ValueChanged<String>? onReleaseAuditLock;
  final void Function(String auditNumber, {required bool reopen})?
  onToggleAuditStatus;

  const ManagerAuditsTable({
    super.key,
    required this.items,
    this.onOpenAuditNumber,
    this.onReleaseAuditLock,
    this.onToggleAuditStatus,
  });

  Future<void> _confirmToggle(
    BuildContext context,
    String auditNumber, {
    required bool reopen,
  }) async {
    final confirmed = await showConfirmDialog(
      context,
      title: reopen ? 'فتح المراجعة للتعديل' : 'إغلاق المراجعة',
      message: reopen
          ? 'هل تريد فتح المراجعة رقم $auditNumber للتعديل؟ ستظل البيانات السابقة محفوظة ويمكن لأي مراجع الدخول والتعديل عليها.'
          : 'هل تريد إغلاق المراجعة رقم $auditNumber كمعتمدة؟ لن يتمكن الموظفون من التعديل عليها (عرض للقراءة فقط).',
      confirmLabel: reopen ? 'فتح للتعديل' : 'إغلاق',
      confirmColor: reopen ? const Color(0xFFD97706) : AppColors.successGreen,
    );
    if (confirmed) onToggleAuditStatus?.call(auditNumber, reopen: reopen);
  }

  Future<void> _confirmRelease(BuildContext context, String auditNumber) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'فك حجز المراجعة',
      message:
          'هل تريد فك حجز المراجعة رقم $auditNumber؟ سيتم حذف المسودة الحالية لإتاحة العملية لمراجع آخر.',
      confirmLabel: 'فك الحجز',
      confirmColor: AppColors.dangerRed,
    );
    if (confirmed) onReleaseAuditLock?.call(auditNumber);
  }

  @override
  Widget build(BuildContext context) {
    return AppDataTable(
      columns: const [
        DataColumn(label: Text('رقم المراجعة', style: _hStyle)),
        DataColumn(label: Text('المراجع', style: _hStyle)),
        DataColumn(label: Text('الإدارة', style: _hStyle)),
        DataColumn(label: Text('العملية', style: _hStyle)),
        DataColumn(label: Text('الحالة', style: _hStyle)),
        DataColumn(label: Text('نسبة الإنجاز', style: _hStyle)),
        DataColumn(label: Text('آخر تحديث', style: _hStyle)),
        DataColumn(label: Text('إجراءات', style: _hStyle)),
      ],
      rows: items.map((a) => _buildRow(context, a)).toList(),
    );
  }

  DataRow _buildRow(BuildContext context, ServerAuditSummary a) {
    final completed = AuditStatus.isApproved(a.status);
    final updatedShort = a.updatedAt.length >= 16
        ? a.updatedAt.substring(0, 16).replaceFirst('T', ' ')
        : a.updatedAt;

    return DataRow(
      cells: [
        DataCell(
          Text(
            a.auditNumber,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryMaroon,
            ),
          ),
        ),
        DataCell(Text(a.auditorName, style: _cStyle)),
        DataCell(Text(a.departmentName, style: _cStyle)),
        DataCell(Text(a.processName, style: _cStyle)),
        DataCell(StatusBadge(label: a.status, positive: completed)),
        DataCell(
          SizedBox(
            width: 90,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${a.progressPercent}%', style: _cStyle),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: a.progressPercent / 100,
                  minHeight: 5,
                  color: completed
                      ? AppColors.successGreen
                      : AppColors.primaryMaroon,
                  backgroundColor: AppColors.border,
                ),
              ],
            ),
          ),
        ),
        DataCell(Text(updatedShort, style: _cStyle)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: onOpenAuditNumber == null
                    ? null
                    : () => onOpenAuditNumber!(a.auditNumber),
                icon: const Icon(Icons.rate_review_outlined, size: 16),
                label: const Text('فتح'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
              if (onToggleAuditStatus != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => _confirmToggle(
                    context,
                    a.auditNumber,
                    reopen: completed,
                  ),
                  tooltip: completed ? 'فتح للتعديل' : 'إغلاق كمعتمدة',
                  icon: Icon(
                    completed
                        ? Icons.edit_note_outlined
                        : Icons.lock_outline,
                    size: 19,
                    color: completed
                        ? const Color(0xFFD97706)
                        : AppColors.successGreen,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
              if (!completed && onReleaseAuditLock != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => _confirmRelease(context, a.auditNumber),
                  tooltip: 'فك حجز العملية',
                  icon: const Icon(
                    Icons.lock_open_outlined,
                    size: 18,
                    color: AppColors.dangerRed,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static const _hStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 12);
  static const _cStyle = TextStyle(fontSize: 12);
}
