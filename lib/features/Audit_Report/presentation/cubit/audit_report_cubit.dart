import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../core/sync/review_workflow_service.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/audit_report_entity.dart';
import '../../domain/usecases/load_or_init_audit_report_usecase.dart';
import '../../domain/usecases/save_audit_report_usecase.dart';
import 'audit_report_state.dart';

class AuditReportCubit extends Cubit<AuditReportState> {
  final LoadOrInitAuditReportUseCase loadOrInitUseCase;
  final SaveAuditReportUseCase saveReportUseCase;

  AuditReportCubit({
    required this.loadOrInitUseCase,
    required this.saveReportUseCase,
  }) : super(const AuditReportInitial());

  Future<Map<String, ReviewNote>> _fetchNotes(int? auditId) async {
    if (auditId == null) return const {};
    try {
      return await ReviewWorkflowService.instance.loadNotes(auditId, 'report');
    } catch (_) {
      return const {};
    }
  }

  Future<void> loadReport({
    required AuditEntity audit,
    required int nonConformitiesCount,
  }) async {
    emit(const AuditReportLoading());
    try {
      final report = await loadOrInitUseCase(
        audit: audit,
        nonConformitiesCount: nonConformitiesCount,
      );
      if (isClosed) return;
      final notes = await _fetchNotes(audit.id);
      if (isClosed) return;
      emit(
        AuditReportLoaded(
          audit: audit,
          report: report,
          notes: notes,
          isCompleted: audit.status == 'مكتملة',
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(const AuditReportError('تعذر تحميل بيانات تقرير المراجعة'));
      }
    }
  }

  void setPreloaded({
    required AuditEntity audit,
    required AuditReportEntity report,
  }) {
    emit(
      AuditReportLoaded(
        audit: audit,
        report: report,
        isCompleted: audit.status == 'مكتملة',
      ),
    );
    unawaited(_reloadNotes());
  }

  Future<void> _reloadNotes() async {
    final current = state;
    if (current is! AuditReportLoaded) return;
    final auditId = current.audit.id;
    final notes = await _fetchNotes(auditId);
    if (isClosed) return;
    final latest = state;
    if (latest is AuditReportLoaded && latest.audit.id == auditId) {
      emit(latest.copyWith(notes: notes));
    }
  }

  void updateReport(AuditReportEntity updated) {
    final current = state;
    if (current is! AuditReportLoaded) return;
    emit(current.copyWith(report: updated, clearFeedback: true));
  }

  Future<bool> save({bool completeAudit = false}) async {
    final current = state;
    if (current is! AuditReportLoaded) return false;
    emit(current.copyWith(isSaving: true, clearFeedback: true));
    try {
      final saved = await saveReportUseCase(
        report: current.report,
        completeAudit: completeAudit,
      );
      if (isClosed) return false;
      final latest = state;
      final notes = latest is AuditReportLoaded ? latest.notes : current.notes;
      emit(
        AuditReportLoaded(
          audit: completeAudit
              ? current.audit.copyWith(status: 'مكتملة')
              : current.audit,
          report: saved,
          notes: notes,
          isSaving: false,
          isCompleted: completeAudit || current.isCompleted,
          feedbackMessage: completeAudit
              ? 'تم إنهاء عملية المراجعة وحفظ التقرير بنجاح'
              : 'تم حفظ تقرير مراجعة الجودة بنجاح',
        ),
      );
      return true;
    } catch (_) {
      if (isClosed) return false;
      final latest = state;
      emit(
        (latest is AuditReportLoaded ? latest : current).copyWith(
          isSaving: false,
          feedbackMessage: 'حدث خطأ أثناء حفظ التقرير',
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
    final current = state;
    if (current is! AuditReportLoaded) return;
    final auditId = current.audit.id;
    if (auditId == null) return;
    try {
      await ReviewWorkflowService.instance.saveFieldNote(
        auditId: auditId,
        auditNumber: current.audit.auditNumber,
        pageType: 'report',
        fieldKey: fieldKey,
        fieldLabel: fieldLabel,
        note: note,
        authorName: authorName,
      );
      final updated = await ReviewWorkflowService.instance.loadNotes(
        auditId,
        'report',
      );
      if (isClosed) return;
      final latest = state;
      if (latest is AuditReportLoaded && latest.audit.id == auditId) {
        emit(latest.copyWith(notes: updated));
      }
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is AuditReportLoaded) {
        emit(
          latest.copyWith(
            feedbackMessage: 'تعذر حفظ الملاحظة',
            isFeedbackError: true,
          ),
        );
      }
    }
  }

  Future<bool> _runWorkflow({
    required Future<void> Function(AuditReportLoaded loaded) action,
    required String errorMessage,
  }) async {
    final current = state;
    if (current is! AuditReportLoaded || current.isSaving) return false;
    final saved = await save();
    if (!saved || isClosed) return false;
    final afterSave = state;
    if (afterSave is! AuditReportLoaded || afterSave.audit.id == null) {
      return false;
    }
    emit(afterSave.copyWith(isSaving: true, clearFeedback: true));
    try {
      await action(afterSave);
      if (!isClosed) {
        final latest = state;
        if (latest is AuditReportLoaded) {
          emit(latest.copyWith(isSaving: false));
        }
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        final latest = state;
        if (latest is AuditReportLoaded) {
          emit(
            latest.copyWith(
              isSaving: false,
              feedbackMessage: errorMessage,
              isFeedbackError: true,
            ),
          );
        }
      }
      return false;
    }
  }

  Future<bool> submitForReview({required String senderName}) {
    return _runWorkflow(
      action: (loaded) => ReviewWorkflowService.instance.submitAuditForManager(
        auditId: loaded.audit.id!,
        auditNumber: loaded.audit.auditNumber,
        processName: loaded.audit.processName,
        senderName: senderName,
        wasRevision: loaded.audit.status == 'تحتاج إعادة نظر',
      ),
      errorMessage: 'تعذر إرسال المراجعة للمدير',
    );
  }

  Future<bool> requestRevision({required String managerName}) {
    return _runWorkflow(
      action: (loaded) => ReviewWorkflowService.instance.requestAuditRevision(
        auditId: loaded.audit.id!,
        auditNumber: loaded.audit.auditNumber,
        processName: loaded.audit.processName,
        auditorUsername: loaded.audit.auditorUsername,
        auditorName: loaded.audit.auditorName,
        managerName: managerName,
      ),
      errorMessage: 'تعذر إرسال ملاحظات إعادة النظر للمراجع',
    );
  }

  Future<bool> approveAudit({required String managerName}) {
    return _runWorkflow(
      action: (loaded) => ReviewWorkflowService.instance.approveAndCloseAudit(
        auditId: loaded.audit.id!,
        auditNumber: loaded.audit.auditNumber,
        processName: loaded.audit.processName,
        auditorUsername: loaded.audit.auditorUsername,
        auditorName: loaded.audit.auditorName,
        managerName: managerName,
      ),
      errorMessage: 'تعذر اعتماد المراجعة وإغلاقها',
    );
  }
}
