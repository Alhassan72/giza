import 'package:equatable/equatable.dart';

import '../../../../shared/entities/corrective_action_entity.dart';

abstract class CorrectiveActionsLogState extends Equatable {
  const CorrectiveActionsLogState();

  @override
  List<Object?> get props => [];
}

class CorrectiveActionsLogInitial extends CorrectiveActionsLogState {
  const CorrectiveActionsLogInitial();
}

class CorrectiveActionsLogLoading extends CorrectiveActionsLogState {
  const CorrectiveActionsLogLoading();
}

class CorrectiveActionsLogLoaded extends CorrectiveActionsLogState {
  final List<CorrectiveActionEntity> allRequests;
  final String numberQuery;
  final String responsibleQuery;
  final String dateQuery;
  final String statusFilter; // 'all', 'open', 'closed'

  const CorrectiveActionsLogLoaded({
    required this.allRequests,
    this.numberQuery = '',
    this.responsibleQuery = '',
    this.dateQuery = '',
    this.statusFilter = 'all',
  });

  List<CorrectiveActionEntity> get filteredRequests {
    return allRequests.where((r) {
      if (numberQuery.trim().isNotEmpty &&
          !r.requestNumber.contains(numberQuery.trim())) {
        return false;
      }
      if (responsibleQuery.trim().isNotEmpty &&
          !r.responsiblePerson.contains(responsibleQuery.trim())) {
        return false;
      }
      if (dateQuery.trim().isNotEmpty &&
          !r.requestDate.contains(dateQuery.trim())) {
        return false;
      }
      if (statusFilter == 'open' && r.isClosed) return false;
      if (statusFilter == 'closed' && !r.isClosed) return false;
      return true;
    }).toList();
  }

  CorrectiveActionsLogLoaded copyWith({
    List<CorrectiveActionEntity>? allRequests,
    String? numberQuery,
    String? responsibleQuery,
    String? dateQuery,
    String? statusFilter,
  }) {
    return CorrectiveActionsLogLoaded(
      allRequests: allRequests ?? this.allRequests,
      numberQuery: numberQuery ?? this.numberQuery,
      responsibleQuery: responsibleQuery ?? this.responsibleQuery,
      dateQuery: dateQuery ?? this.dateQuery,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  @override
  List<Object?> get props => [
    allRequests,
    numberQuery,
    responsibleQuery,
    dateQuery,
    statusFilter,
  ];
}

class CorrectiveActionsLogError extends CorrectiveActionsLogState {
  final String message;

  const CorrectiveActionsLogError(this.message);

  @override
  List<Object?> get props => [message];
}
