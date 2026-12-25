import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../core/utils/pdf_actions_helper.dart';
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

  Future<void> _openPdf(
    BuildContext context, {
    required String title,
    required String? path,
  }) async {
    if (path == null || !await File(path).exists()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ملف PDF غير متاح بعد لهذه المرحلة'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;
    final bytes = await File(path).readAsBytes();
    if (!context.mounted) return;

    await PdfActionsHelper.preview(
      context,
      title: title,
      fileName: path.split(Platform.pathSeparator).last,
      buildBytes: () async => bytes,
    );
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
        DataColumn(label: Text('المستندات PDF', style: _hStyle)),
        DataColumn(label: Text('مراجعة', style: _hStyle)),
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
          Wrap(
            spacing: 6,
            children: [
              _pdfChip(
                label: 'F:06',
                enabled: a.checklistPdfPath != null,
                onTap: () => _openPdf(
                  context,
                  title: 'قائمة الأسئلة - ${a.auditNumber}',
                  path: a.checklistPdfPath,
                ),
              ),
              _pdfChip(
                label: 'F:10',
                enabled: a.hasReport && a.reportPdfPath != null,
                onTap: () => _openPdf(
                  context,
                  title: 'تقرير الجودة - ${a.auditNumber}',
                  path: a.reportPdfPath,
                ),
              ),
              if (a.carPdfPath != null)
                _pdfChip(
                  label: 'F:01',
                  enabled: true,
                  onTap: () => _openPdf(
                    context,
                    title: 'إجراء تصحيحي - ${a.auditNumber}',
                    path: a.carPdfPath,
                  ),
                ),
            ],
          ),
        ),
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

  Widget _pdfChip({
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: enabled ? AppColors.primaryMaroonLight : AppColors.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: enabled ? AppColors.primaryMaroon : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: enabled ? AppColors.primaryMaroon : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  static const _hStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 12);
  static const _cStyle = TextStyle(fontSize: 12);
}
