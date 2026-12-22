import 'package:equatable/equatable.dart';

import '../../../../core/sync/review_workflow_models.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/question_item_entity.dart';

abstract class QuestionsState extends Equatable {
  const QuestionsState();

  @override
  List<Object?> get props => [];
}

class QuestionsInitial extends QuestionsState {
  const QuestionsInitial();
}

class QuestionsLoading extends QuestionsState {
  const QuestionsLoading();
}

class QuestionsLoaded extends QuestionsState {
  final AuditEntity audit;
  final List<QuestionItemEntity> items;
  final bool isSaving;
  final Map<String, ReviewNote> notes;
  final String? feedbackMessage;
  final bool isFeedbackError;

  const QuestionsLoaded({
    required this.audit,
    required this.items,
    this.isSaving = false,
    this.notes = const {},
    this.feedbackMessage,
    this.isFeedbackError = false,
  });

  QuestionsLoaded copyWith({
    AuditEntity? audit,
    List<QuestionItemEntity>? items,
    bool? isSaving,
    Map<String, ReviewNote>? notes,
    String? feedbackMessage,
    bool? isFeedbackError,
    bool clearFeedback = false,
  }) {
    return QuestionsLoaded(
      audit: audit ?? this.audit,
      items: items ?? this.items,
      isSaving: isSaving ?? this.isSaving,
      notes: notes ?? this.notes,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isFeedbackError: clearFeedback
          ? false
          : (isFeedbackError ?? this.isFeedbackError),
    );
  }

  @override
  List<Object?> get props => [
    audit,
    items,
    isSaving,
    notes,
    feedbackMessage,
    isFeedbackError,
  ];
}

class QuestionsError extends QuestionsState {
  final String message;

  const QuestionsError(this.message);

  @override
  List<Object?> get props => [message];
}
