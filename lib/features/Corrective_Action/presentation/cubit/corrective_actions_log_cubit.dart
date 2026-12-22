import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_all_corrective_actions_usecase.dart';
import 'corrective_actions_log_state.dart';

class CorrectiveActionsLogCubit extends Cubit<CorrectiveActionsLogState> {
  final GetAllCorrectiveActionsUseCase getAllUseCase;
  String? _requesterUsername;
  bool _isManager = false;

  CorrectiveActionsLogCubit({required this.getAllUseCase})
    : super(const CorrectiveActionsLogInitial());

  Future<void> loadRequests({
    String? requesterUsername,
    bool? isManager,
  }) async {
    if (requesterUsername != null) _requesterUsername = requesterUsername;
    if (isManager != null) _isManager = isManager;
    emit(const CorrectiveActionsLogLoading());
    try {
      final list = await getAllUseCase(
        requesterUsername: _requesterUsername,
        isManager: _isManager,
      );
      emit(CorrectiveActionsLogLoaded(allRequests: list));
    } catch (_) {
      emit(
        const CorrectiveActionsLogError(
          'تعذر تحميل سجل طلبات الأعمال التصحيحية',
        ),
      );
    }
  }

  void updateFilters({
    String? numberQuery,
    String? responsibleQuery,
    String? dateQuery,
    String? statusFilter,
  }) {
    final current = state;
    if (current is! CorrectiveActionsLogLoaded) return;
    emit(
      current.copyWith(
        numberQuery: numberQuery,
        responsibleQuery: responsibleQuery,
        dateQuery: dateQuery,
        statusFilter: statusFilter,
      ),
    );
  }
}
