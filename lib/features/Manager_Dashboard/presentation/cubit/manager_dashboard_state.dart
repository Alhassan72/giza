import 'package:equatable/equatable.dart';

import '../../../../core/sync/server_sync_models.dart';
import '../../../../shared/entities/department_entity.dart';
import '../../../../shared/entities/user_entity.dart';

abstract class ManagerDashboardState extends Equatable {
  const ManagerDashboardState();

  @override
  List<Object?> get props => [];
}

class ManagerDashboardInitial extends ManagerDashboardState {
  const ManagerDashboardInitial();
}

class ManagerDashboardLoading extends ManagerDashboardState {
  const ManagerDashboardLoading();
}

class ManagerDashboardLoaded extends ManagerDashboardState {
  final List<ServerAuditSummary> audits;
  final List<UserEntity> users;
  final List<DepartmentEntity> departments;
  final String currentCycle;
  final String searchQuery;
  final String statusFilter;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const ManagerDashboardLoaded({
    required this.audits,
    required this.users,
    required this.departments,
    required this.currentCycle,
    this.searchQuery = '',
    this.statusFilter = 'all',
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  List<ServerAuditSummary> get filteredAudits {
    return audits.where((a) {
      final q = searchQuery.trim();
      if (q.isNotEmpty &&
          !a.auditNumber.contains(q) &&
          !a.auditorName.contains(q) &&
          !a.departmentName.contains(q) &&
          !a.processName.contains(q)) {
        return false;
      }
      if (statusFilter == 'completed' && a.status != 'مكتملة') return false;
      if (statusFilter == 'in_progress' && a.status == 'مكتملة') return false;
      return true;
    }).toList();
  }

  ManagerDashboardLoaded copyWith({
    List<ServerAuditSummary>? audits,
    List<UserEntity>? users,
    List<DepartmentEntity>? departments,
    String? currentCycle,
    String? searchQuery,
    String? statusFilter,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isErrorFeedback,
  }) {
    return ManagerDashboardLoaded(
      audits: audits ?? this.audits,
      users: users ?? this.users,
      departments: departments ?? this.departments,
      currentCycle: currentCycle ?? this.currentCycle,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      isErrorFeedback: isErrorFeedback ?? this.isErrorFeedback,
    );
  }

  @override
  List<Object?> get props => [
    audits,
    users,
    departments,
    currentCycle,
    searchQuery,
    statusFilter,
    feedbackMessage,
    isErrorFeedback,
  ];
}

class ManagerDashboardError extends ManagerDashboardState {
  final String message;

  const ManagerDashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
