import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_theme.dart';
import '../cubit/manager_dashboard_cubit.dart';
import '../cubit/manager_dashboard_state.dart';
import 'manager_audits_table.dart';
import 'manager_stats_row.dart';

class ManagerAuditsTab extends StatelessWidget {
  final ManagerDashboardLoaded state;
  final ValueChanged<String>? onOpenAuditNumber;

  const ManagerAuditsTab({
    super.key,
    required this.state,
    this.onOpenAuditNumber,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ManagerDashboardCubit>();
    final filtered = state.filteredAudits;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ManagerStatsRow(
                audits: state.audits,
                currentCycle: state.currentCycle,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFilterBar(cubit),
                    const SizedBox(height: 16),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(
                          child: Text(
                            'لا توجد مراجعات متزامنة على السيرفر حتى الآن.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      ManagerAuditsTable(
                        items: filtered,
                        onOpenAuditNumber: onOpenAuditNumber,
                        onReleaseAuditLock: cubit.releaseAuditLock,
                        onToggleAuditStatus: cubit.toggleAuditStatus,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(ManagerDashboardCubit cubit) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            onChanged: (v) => cubit.updateFilters(searchQuery: v),
            decoration: const InputDecoration(
              hintText: 'ابحث برقم المراجعة، المراجع، الإدارة...',
              prefixIcon: Icon(Icons.search, size: 18),
              isDense: true,
            ),
          ),
        ),
        Wrap(
          spacing: 10,
          children: [
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<String>(
                initialValue: state.statusFilter,
                isExpanded: true,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('جميع الحالات')),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text('المكتملة فقط'),
                  ),
                  DropdownMenuItem(
                    value: 'in_progress',
                    child: Text('قيد التنفيذ'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) cubit.updateFilters(statusFilter: v);
                },
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => cubit.loadAll(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('تحديث الآن'),
            ),
          ],
        ),
      ],
    );
  }
}
