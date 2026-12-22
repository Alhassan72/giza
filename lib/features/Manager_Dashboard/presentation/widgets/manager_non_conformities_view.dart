import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../controllers/manager_non_conformities_actions.dart';
import '../cubit/manager_non_conformities_cubit.dart';
import '../cubit/manager_non_conformities_state.dart';
import '../models/non_conformity_search_field.dart';
import 'non_conformity_department_card.dart';
import 'non_conformity_details_dialog.dart';
import 'non_conformity_empty_state.dart';
import 'non_conformity_search_bar.dart';

/// Manager section listing non-conformity items grouped by department and
/// process, with search and corrective-action creation.
class ManagerNonConformitiesView extends StatelessWidget {
  final ManagerNonConformitiesActions actions;

  const ManagerNonConformitiesView({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      ManagerNonConformitiesCubit,
      ManagerNonConformitiesState
    >(
      builder: (context, state) {
        final cubit = context.read<ManagerNonConformitiesCubit>();
        final loaded = state is ManagerNonConformitiesLoaded ? state : null;
        final isLoading =
            state is ManagerNonConformitiesLoading ||
            (loaded?.isLoading ?? false);
        final grouped =
            loaded?.groupedItems ??
            const <String, Map<String, List<NonConformityItemSummary>>>{};

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'طلب إجراء تصحيحي — بنود عدم التوافق',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: cubit.load,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('تحديث'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  NonConformitySearchBar(
                    searchField:
                        loaded?.searchField ?? NonConformitySearchField.all,
                    onFieldChanged: cubit.setSearchField,
                    onQueryChanged: cubit.setSearchQuery,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: state is ManagerNonConformitiesError
                        ? Center(child: Text(state.message))
                        : isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : grouped.isEmpty
                        ? const NonConformityEmptyState()
                        : ListView(
                            children: [
                              for (final entry in grouped.entries)
                                NonConformityDepartmentCard(
                                  departmentName: entry.key,
                                  processes: entry.value,
                                  onShowDetails: (item) =>
                                      NonConformityDetailsDialog.show(
                                        context,
                                        item: item,
                                        onCreateCorrectiveAction: () =>
                                            actions.openCorrectiveAction(
                                              context,
                                              item,
                                            ),
                                      ),
                                  onCreateCar: (item) => actions
                                      .openCorrectiveAction(context, item),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
