import 'package:equatable/equatable.dart';

import '../../../../shared/entities/corrective_action_entity.dart';

abstract class CorrectiveActionFormState extends Equatable {
  const CorrectiveActionFormState();

  @override
  List<Object?> get props => [];
}

class CorrectiveActionFormInitial extends CorrectiveActionFormState {
  const CorrectiveActionFormInitial();
}

class CorrectiveActionFormLoading extends CorrectiveActionFormState {
  const CorrectiveActionFormLoading();
}

class CorrectiveActionFormLoaded extends CorrectiveActionFormState {
  final CorrectiveActionEntity request;
  final bool isSaving;
  final String? feedbackMessage;

  const CorrectiveActionFormLoaded({
    required this.request,
    this.isSaving = false,
    this.feedbackMessage,
  });

  CorrectiveActionFormLoaded copyWith({
    CorrectiveActionEntity? request,
    bool? isSaving,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return CorrectiveActionFormLoaded(
      request: request ?? this.request,
      isSaving: isSaving ?? this.isSaving,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [request, isSaving, feedbackMessage];
}

class CorrectiveActionFormError extends CorrectiveActionFormState {
  final String message;

  const CorrectiveActionFormError(this.message);

  @override
  List<Object?> get props => [message];
}
