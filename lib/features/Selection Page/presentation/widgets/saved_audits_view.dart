import 'package:flutter/material.dart';

import '../../../../core/utils/app_theme.dart';
import '../../../../shared/constants/audit_status.dart';
import '../../../../shared/entities/audit_entity.dart';

class SavedAuditsView extends StatefulWidget {
  final bool isLoading;
  final List<AuditEntity> audits;
  final VoidCallback onStartNew;
  final ValueChanged<AuditEntity> onOpenAudit;

  const SavedAuditsView({
    super.key,
    required this.isLoading,
    required this.audits,
    required this.onStartNew,
    required this.onOpenAudit,
  });

  @override
  State<SavedAuditsView> createState() => _SavedAuditsViewState();
}

class _SavedAuditsViewState extends State<SavedAuditsView> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    if (AuditStatus.isApproved(status)) return AppColors.successGreen;
    if (status == AuditStatus.pendingApproval) return AppColors.goldBadgeText;
    if (AuditStatus.isRevision(status)) return AppColors.dangerRed;
    return AppColors.primaryMaroon;
  }

  List<AuditEntity> get _filteredAudits {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.audits;
    return widget.audits.where((a) {
      return a.auditNumber.toLowerCase().contains(q) ||
          a.departmentName.toLowerCase().contains(q) ||
          a.processName.toLowerCase().contains(q) ||
          a.auditorName.toLowerCase().contains(q) ||
          a.status.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAudits;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'مراجعاتي المحفوظة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: widget.onStartNew,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('بدء مراجعة جديدة'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText:
                      'ابحث برقم المراجعة، الإدارة، العملية، المراجع أو الحالة...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: widget.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                    ? _emptyState(hasQuery: _query.trim().isNotEmpty)
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final audit = filtered[index];
                          final statusColor = _statusColor(audit.status);
                          final approved = AuditStatus.isApproved(audit.status);
                          return ListTile(
                            tileColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            leading: const CircleAvatar(
                              backgroundColor: AppColors.primaryMaroonLight,
                              child: Icon(
                                Icons.assignment_outlined,
                                color: AppColors.primaryMaroon,
                              ),
                            ),
                            title: Text(
                              '${audit.auditNumber} — ${audit.departmentName} (${audit.processName})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'المراجع: ${audit.auditorName} • التاريخ: ${audit.plannedDate}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      audit.status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: ElevatedButton(
                              onPressed: () => widget.onOpenAudit(audit),
                              child: Text(approved ? 'عرض' : 'فتح / استكمال'),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState({required bool hasQuery}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          hasQuery
              ? 'لا توجد نتائج مطابقة للبحث.'
              : 'لا توجد مراجعات محفوظة حتى الآن.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
