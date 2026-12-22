import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/entities/corrective_action_entity.dart';
import '../../domain/usecases/create_corrective_action_usecase.dart';
import '../../domain/usecases/save_corrective_action_usecase.dart';
import 'corrective_action_form_state.dart';

class CorrectiveActionFormCubit extends Cubit<CorrectiveActionFormState> {
  final CreateCorrectiveActionUseCase createUseCase;
  final SaveCorrectiveActionUseCase saveUseCase;

  CorrectiveActionFormCubit({
    required this.createUseCase,
    required this.saveUseCase,
  }) : super(const CorrectiveActionFormInitial());

  Future<void> initNew({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  }) async {
    emit(const CorrectiveActionFormLoading());
    try {
      final created = await createUseCase(
        auditId: auditId,
        auditNumber: auditNumber,
        requesterName: requesterName,
        requesterUsername: requesterUsername,
        initialDescription: initialDescription,
      );
      emit(CorrectiveActionFormLoaded(request: created));
    } catch (_) {
      emit(const CorrectiveActionFormError('تعذر إنشاء طلب الإجراء التصحيحي'));
    }
  }

  void loadExisting(CorrectiveActionEntity existing) {
    emit(CorrectiveActionFormLoaded(request: existing));
  }

  void updateRequest(CorrectiveActionEntity updated) {
    final current = state;
    if (current is! CorrectiveActionFormLoaded) return;
    emit(current.copyWith(request: updated, clearFeedback: true));
  }

  Future<bool> save() async {
    final current = state;
    if (current is! CorrectiveActionFormLoaded) return false;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      final saved = await saveUseCase(current.request);
      emit(
        CorrectiveActionFormLoaded(
          request: saved,
          isSaving: false,
          feedbackMessage: 'تم حفظ طلب الإجراء التصحيحي بنجاح',
        ),
      );
      return true;
    } catch (_) {
      emit(
        current.copyWith(
          isSaving: false,
          feedbackMessage: 'حدث خطأ أثناء حفظ الطلب',
        ),
      );
      return false;
    }
  }
}
