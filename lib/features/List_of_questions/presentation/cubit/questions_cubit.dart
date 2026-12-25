import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../core/sync/review_workflow_service.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/question_item_entity.dart';
import '../../domain/usecases/create_or_load_audit_usecase.dart';
import '../../domain/usecases/save_questions_usecase.dart';
import 'questions_state.dart';

class QuestionsCubit extends Cubit<QuestionsState> {
  final CreateOrLoadAuditUseCase createOrLoadAuditUseCase;
  final SaveQuestionsUseCase saveQuestionsUseCase;
  bool _hasUnsavedChanges = false;

  bool get hasUnsavedChanges =>
      _hasUnsavedChanges ||
      (state is QuestionsLoaded && (state as QuestionsLoaded).audit.id == null);

  QuestionsCubit({
    required this.createOrLoadAuditUseCase,
    required this.saveQuestionsUseCase,
  }) : super(const QuestionsInitial());

  Future<Map<String, ReviewNote>> _fetchNotes(int? auditId) async {
    if (auditId == null) return const {};
    try {
      return await ReviewWorkflowService.instance.loadNotes(
        auditId,
        'checklist',
      );
    } catch (_) {
      return const {};
    }
  }

  Future<void> startNewAudit({
    required int auditorId,
    required String auditorName,
    String auditorUsername = '',
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  }) async {
    emit(const QuestionsLoading());
    try {
      final result = await createOrLoadAuditUseCase.create(
        auditorId: auditorId,
        auditorName: auditorName,
        auditorUsername: auditorUsername,
        departmentId: departmentId,
        departmentName: departmentName,
        processId: processId,
        processName: processName,
        processCode: processCode,
        plannedDate: plannedDate,
      );
      if (isClosed) return;
      final notes = await _fetchNotes(result.audit.id);
      if (isClosed) return;
      _hasUnsavedChanges = result.audit.id == null;
      emit(
        QuestionsLoaded(audit: result.audit, items: result.items, notes: notes),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          const QuestionsError('تعذر إنشاء المراجعة الجديدة في قاعدة البيانات'),
        );
      }
    }
  }

  Future<void> loadExistingAudit(int auditId) async {
    emit(const QuestionsLoading());
    try {
      final result = await createOrLoadAuditUseCase.loadById(auditId);
      if (isClosed) return;
      final notes = await _fetchNotes(result.audit.id);
      if (isClosed) return;
      _hasUnsavedChanges = false;
      emit(
        QuestionsLoaded(audit: result.audit, items: result.items, notes: notes),
      );
    } catch (_) {
      if (!isClosed) {
        emit(const QuestionsError('تعذر تحميل بيانات المراجعة'));
      }
    }
  }

  void updateAuditMetadata(AuditEntity updatedAudit) {
    final current = state;
    if (current is! QuestionsLoaded) return;
    _hasUnsavedChanges = true;
    emit(current.copyWith(audit: updatedAudit, clearFeedback: true));
  }

  void addItem() {
    final current = state;
    if (current is! QuestionsLoaded) return;
    _hasUnsavedChanges = true;
    final nextNumber = current.items.length + 1;
    final updatedItems = [
      ...current.items,
      QuestionItemEntity(
        auditId: current.audit.id,
        itemNumber: nextNumber,
        requirement: '',
        isCompliant: null,
        physicalEvidence: '',
      ),
    ];
    emit(current.copyWith(items: updatedItems, clearFeedback: true));
  }

  void updateItem(int index, QuestionItemEntity updated) {
    final current = state;
    if (current is! QuestionsLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    _hasUnsavedChanges = true;
    final updatedItems = List<QuestionItemEntity>.from(current.items);
    updatedItems[index] = updated;
    emit(current.copyWith(items: updatedItems, clearFeedback: true));
  }

  void removeItem(int index) {
    final current = state;
    if (current is! QuestionsLoaded) return;
    if (index < 0 || index >= current.items.length) return;
    _hasUnsavedChanges = true;
    final updatedItems = List<QuestionItemEntity>.from(current.items)
      ..removeAt(index);

    final renumbered = <QuestionItemEntity>[
      for (var i = 0; i < updatedItems.length; i++)
        updatedItems[i].copyWith(itemNumber: i + 1),
    ];

    emit(current.copyWith(items: renumbered, clearFeedback: true));
  }

  void setBusy(bool busy) {
    if (isClosed) return;
    final current = state;
    if (current is! QuestionsLoaded || current.isSaving == busy) return;
    emit(current.copyWith(isSaving: busy, clearFeedback: true));
  }

  Future<bool> save({bool keepBusy = false}) async {
    final current = state;
    if (current is! QuestionsLoaded) return false;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      final result = await saveQuestionsUseCase(
        audit: current.audit,
        items: current.items,
      );
      if (isClosed) return false;
      final latestNotes = state is QuestionsLoaded
          ? (state as QuestionsLoaded).notes
          : current.notes;
      _hasUnsavedChanges = false;
      emit(
        QuestionsLoaded(
          audit: result.audit,
          items: result.items,
          notes: latestNotes,
          isSaving: keepBusy,
          feedbackMessage: 'تم حفظ قائمة الأسئلة بنجاح',
          isFeedbackError: false,
        ),
      );
      return true;
    } on StateError catch (e) {
      if (isClosed) return false;
      final latest = state;
      emit(
        (latest is QuestionsLoaded ? latest : current).copyWith(
          isSaving: false,
          feedbackMessage: e.message,
          isFeedbackError: true,
        ),
      );
      return false;
    } catch (_) {
      if (isClosed) return false;
      final latest = state;
      emit(
        (latest is QuestionsLoaded ? latest : current).copyWith(
          isSaving: false,
          feedbackMessage: 'حدث خطأ أثناء حفظ البيانات',
          isFeedbackError: true,
        ),
      );
      return false;
    }
  }

  Future<void> saveFieldNote({
    required String fieldKey,
    required String fieldLabel,
    required String note,
    required String authorName,
  }) async {
    var current = state;
    if (current is! QuestionsLoaded) return;
    if (current.audit.id == null) {
      final saved = await save();
      if (!saved || isClosed) return;
      current = state;
      if (current is! QuestionsLoaded) return;
    }
    final auditId = current.audit.id;
    if (auditId == null) return;
    try {
      await ReviewWorkflowService.instance.saveFieldNote(
        auditId: auditId,
        auditNumber: current.audit.auditNumber,
        pageType: 'checklist',
        fieldKey: fieldKey,
        fieldLabel: fieldLabel,
        note: note,
        authorName: authorName,
      );
      final updated = await ReviewWorkflowService.instance.loadNotes(
        auditId,
        'checklist',
      );
      if (isClosed) return;
      final latest = state;
      if (latest is QuestionsLoaded && latest.audit.id == auditId) {
        emit(latest.copyWith(notes: updated));
      }
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is QuestionsLoaded) {
        emit(
          latest.copyWith(
            feedbackMessage: 'تعذر حفظ الملاحظة',
            isFeedbackError: true,
          ),
        );
      }
    }
  }

  Future<bool> requestRevision({required String managerName}) async {
    final current = state;
    if (current is! QuestionsLoaded ||
        current.audit.id == null ||
        current.isSaving) {
      return false;
    }
    final saved = await save();
    if (!saved || isClosed) return false;
    final afterSave = state;
    if (afterSave is! QuestionsLoaded || afterSave.audit.id == null) {
      return false;
    }
    final auditId = afterSave.audit.id!;
    emit(afterSave.copyWith(isSaving: true, clearFeedback: true));
    try {
      await ReviewWorkflowService.instance.updateAuditStatusAndSync(
        auditId: auditId,
        status: 'تحتاج إعادة نظر',
      );
      final recipient = afterSave.audit.auditorUsername.isNotEmpty
          ? afterSave.audit.auditorUsername
          : afterSave.audit.auditorName;
      await ReviewWorkflowService.instance.sendNotification(
        recipientUsername: recipient,
        senderName: managerName,
        title: 'مطلوب إعادة النظر في المراجعة',
        message:
            'أضاف المدير $managerName ملاحظات على المراجعة رقم ${afterSave.audit.auditNumber} (${afterSave.audit.processName}). يرجى المراجعة والتعديل.',
        auditNumber: afterSave.audit.auditNumber,
        type: 'revision_requested',
      );
      if (!isClosed) {
        final latest = state;
        if (latest is QuestionsLoaded) {
          emit(
            latest.copyWith(
              audit: latest.audit.copyWith(status: 'تحتاج إعادة نظر'),
              isSaving: false,
            ),
          );
        }
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        final latest = state;
        if (latest is QuestionsLoaded) {
          emit(
            latest.copyWith(
              isSaving: false,
              feedbackMessage: 'تعذر إرسال ملاحظات إعادة النظر للمراجع',
              isFeedbackError: true,
            ),
          );
        }
      }
      return false;
    }
  }

  Future<bool> resubmitToManager({required String senderName}) async {
    final current = state;
    if (current is! QuestionsLoaded ||
        current.audit.id == null ||
        current.isSaving) {
      return false;
    }
    final saved = await save();
    if (!saved || isClosed) return false;
    final afterSave = state;
    if (afterSave is! QuestionsLoaded || afterSave.audit.id == null) {
      return false;
    }
    emit(afterSave.copyWith(isSaving: true, clearFeedback: true));
    try {
      await ReviewWorkflowService.instance.submitAuditForManager(
        auditId: afterSave.audit.id!,
        auditNumber: afterSave.audit.auditNumber,
        processName: afterSave.audit.processName,
        senderName: senderName,
        wasRevision: true,
      );
      if (!isClosed) {
        final latest = state;
        if (latest is QuestionsLoaded) {
          emit(latest.copyWith(isSaving: false));
        }
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        final latest = state;
        if (latest is QuestionsLoaded) {
          emit(
            latest.copyWith(
              isSaving: false,
              feedbackMessage: 'تعذر إرسال المراجعة للمدير',
              isFeedbackError: true,
            ),
          );
        }
      }
      return false;
    }
  }
}
