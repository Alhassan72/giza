import 'package:equatable/equatable.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../models/non_conformity_search_field.dart';

abstract class ManagerNonConformitiesState extends Equatable {
  const ManagerNonConformitiesState();

  @override
  List<Object?> get props => [];
}

class ManagerNonConformitiesLoading extends ManagerNonConformitiesState {
  const ManagerNonConformitiesLoading();
}

class ManagerNonConformitiesError extends ManagerNonConformitiesState {
  final String message;

  const ManagerNonConformitiesError(this.message);

  @override
  List<Object?> get props => [message];
}

class ManagerNonConformitiesLoaded extends ManagerNonConformitiesState {
  final List<NonConformityItemSummary> items;
  final bool isLoading;
  final String searchQuery;
  final NonConformitySearchField searchField;

  const ManagerNonConformitiesLoaded({
    required this.items,
    this.isLoading = false,
    this.searchQuery = '',
    this.searchField = NonConformitySearchField.all,
  });

  List<NonConformityItemSummary> get filteredItems {
    final q = searchQuery.trim();
    if (q.isEmpty) return items;
    return items.where((item) => searchField.matches(item, q)).toList();
  }

  Map<String, Map<String, List<NonConformityItemSummary>>> get groupedItems {
    final grouped = <String, Map<String, List<NonConformityItemSummary>>>{};
    for (final item in filteredItems) {
      grouped
          .putIfAbsent(item.departmentName, () => {})
          .putIfAbsent(item.processName, () => [])
          .add(item);
    }
    return grouped;
  }

  ManagerNonConformitiesLoaded copyWith({
    List<NonConformityItemSummary>? items,
    bool? isLoading,
    String? searchQuery,
    NonConformitySearchField? searchField,
  }) {
    return ManagerNonConformitiesLoaded(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      searchField: searchField ?? this.searchField,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, searchQuery, searchField];
}
