import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../models/non_conformity_search_field.dart';
import 'manager_non_conformities_state.dart';

typedef NonConformityItemsLoader =
    Future<List<NonConformityItemSummary>> Function();

class ManagerNonConformitiesCubit extends Cubit<ManagerNonConformitiesState> {
  final NonConformityItemsLoader loadItems;

  ManagerNonConformitiesCubit({required this.loadItems})
    : super(const ManagerNonConformitiesLoading());

  Future<void> load() async {
    final prev = state;
    final loaded = prev is ManagerNonConformitiesLoaded ? prev : null;
    if (loaded == null) {
      emit(const ManagerNonConformitiesLoading());
    } else {
      emit(loaded.copyWith(isLoading: true));
    }
    try {
      final items = await loadItems();
      if (isClosed) return;
      emit(
        ManagerNonConformitiesLoaded(
          items: items,
          searchQuery: loaded?.searchQuery ?? '',
          searchField: loaded?.searchField ?? NonConformitySearchField.all,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(const ManagerNonConformitiesError('تعذر تحميل بنود عدم التوافق'));
    }
  }

  void setSearchQuery(String query) {
    final current = state;
    if (current is! ManagerNonConformitiesLoaded) return;
    emit(current.copyWith(searchQuery: query));
  }

  void setSearchField(NonConformitySearchField field) {
    final current = state;
    if (current is! ManagerNonConformitiesLoaded) return;
    emit(current.copyWith(searchField: field));
  }
}
