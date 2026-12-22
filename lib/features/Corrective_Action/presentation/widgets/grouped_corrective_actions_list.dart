import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/server_audit_sync.dart';
import '../../../../core/sync/server_config_sync.dart';
import '../../../../core/utils/app_theme.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import 'corrective_actions_log_table.dart';

class GroupedCorrectiveActionsList extends StatefulWidget {
  final List<CorrectiveActionEntity> requests;
  final ValueChanged<CorrectiveActionEntity> onOpenRequest;

  const GroupedCorrectiveActionsList({
    super.key,
    required this.requests,
    required this.onOpenRequest,
  });

  @override
  State<GroupedCorrectiveActionsList> createState() =>
      _GroupedCorrectiveActionsListState();
}

class _GroupedCorrectiveActionsListState
    extends State<GroupedCorrectiveActionsList> {
  Map<int, ({String dept, String proc})> _byAuditId = const {};
  Map<String, ({String dept, String proc})> _byAuditNumber = const {};
  bool _loadedLookup = false;

  @override
  void initState() {
    super.initState();
    _loadAuditLookup();
  }

  Future<void> _loadAuditLookup() async {
    try {
      final db = AppDatabase.instance;
      final audits = await ServerAuditSync(
        db,
        ServerConfigSync(db),
      ).loadAllSavedAuditsMerged();

      final byId = <int, ({String dept, String proc})>{};
      final byNum = <String, ({String dept, String proc})>{};
      for (final a in audits) {
        final pair = (dept: a.departmentName, proc: a.processName);
        if (a.id != null) byId[a.id!] = pair;
        if (a.auditNumber.isNotEmpty) byNum[a.auditNumber] = pair;
      }
      if (mounted) {
        setState(() {
          _byAuditId = byId;
          _byAuditNumber = byNum;
          _loadedLookup = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadedLookup = true);
    }
  }

  ({String dept, String proc}) _resolveDeptAndProcess(
    CorrectiveActionEntity r,
  ) {
    if (r.auditId != null && _byAuditId.containsKey(r.auditId)) {
      return _byAuditId[r.auditId]!;
    }
    if (r.sourceInternalAuditNo.isNotEmpty &&
        _byAuditNumber.containsKey(r.sourceInternalAuditNo)) {
      return _byAuditNumber[r.sourceInternalAuditNo]!;
    }
    // Fallback: parse "الإدارة: X — العملية: Y" if present in description
    final match = RegExp(r'الإدارة:\s*(.+?)\s*—\s*العملية:\s*([^\n]+)')
        .firstMatch(r.nonConformityDescription);
    if (match != null) {
      return (dept: match.group(1)!.trim(), proc: match.group(2)!.trim());
    }
    return (dept: 'طلبات عامة', proc: 'إجراءات عامة');
  }

  @override
  Widget build(BuildContext context) {
    if (!_loadedLookup) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (widget.requests.isEmpty) {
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

    final grouped = <String, Map<String, List<CorrectiveActionEntity>>>{};
    for (final r in widget.requests) {
      final info = _resolveDeptAndProcess(r);
      grouped
          .putIfAbsent(info.dept, () => {})
          .putIfAbsent(info.proc, () => [])
          .add(r);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final deptEntry in grouped.entries)
          _buildDepartmentCard(deptEntry.key, deptEntry.value),
      ],
    );
  }

  Widget _buildDepartmentCard(
    String deptName,
    Map<String, List<CorrectiveActionEntity>> processes,
  ) {
    final total = processes.values.fold<int>(
      0,
      (sum, list) => sum + list.length,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: true,
        backgroundColor: AppColors.background,
        collapsedBackgroundColor: AppColors.background,
        leading: const CircleAvatar(
          radius: 17,
          backgroundColor: AppColors.primaryMaroonLight,
          child: Icon(
            Icons.apartment_outlined,
            color: AppColors.primaryMaroon,
            size: 18,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                deptName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryMaroonLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$total طلب',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryMaroon,
                ),
              ),
            ),
          ],
        ),
        children: [
          for (final procEntry in processes.entries)
            _buildProcessSection(procEntry.key, procEntry.value),
        ],
      ),
    );
  }

  Widget _buildProcessSection(
    String procName,
    List<CorrectiveActionEntity> requests,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: true,
          backgroundColor: Colors.white,
          collapsedBackgroundColor: Colors.white,
          title: Row(
            children: [
              const Icon(
                Icons.settings_suggest_outlined,
                size: 18,
                color: AppColors.primaryMaroon,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  procName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: AppColors.primaryMaroon,
                  ),
                ),
              ),
              Text(
                '${requests.length} طلبات',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: CorrectiveActionsLogTable(
                requests: requests,
                onOpenRequest: widget.onOpenRequest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
