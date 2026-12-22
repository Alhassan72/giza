import 'package:equatable/equatable.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/audit_report_entity.dart';

abstract class AuditReportState extends Equatable {
  const AuditReportState();

  @override
  List<Object?> get props => [];
}

class AuditReportInitial extends AuditReportState {
  const AuditReportInitial();
}

class AuditReportLoading extends AuditReportState {
  const AuditReportLoading();
}

class AuditReportLoaded extends AuditReportState {
  final AuditEntity audit;
  final AuditReportEntity report;
  final bool isSaving;
  final Map<String, ReviewNote> notes;
  final String? feedbackMessage;
  final bool isFeedbackError;
  final bool isCompleted;

  const AuditReportLoaded({
    required this.audit,
    required this.report,
    this.isSaving = false,
    this.notes = const {},
    this.feedbackMessage,
    this.isFeedbackError = false,
    this.isCompleted = false,
  });

  AuditReportLoaded copyWith({
    AuditEntity? audit,
    AuditReportEntity? report,
    bool? isSaving,
    Map<String, ReviewNote>? notes,
    String? feedbackMessage,
    bool? isFeedbackError,
    bool clearFeedback = false,
    bool? isCompleted,
  }) {
    return AuditReportLoaded(
      audit: audit ?? this.audit,
      report: report ?? this.report,
      isSaving: isSaving ?? this.isSaving,
      notes: notes ?? this.notes,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isFeedbackError: clearFeedback
          ? false
          : (isFeedbackError ?? this.isFeedbackError),
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
    audit,
    report,
    isSaving,
    notes,
    feedbackMessage,
    isFeedbackError,
    isCompleted,
  ];
}

class AuditReportError extends AuditReportState {
  final String message;

  const AuditReportError(this.message);

  @override
  List<Object?> get props => [message];
}
