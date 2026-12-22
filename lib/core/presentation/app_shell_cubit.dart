import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/entities/audit_entity.dart';
import '../navigation/sidebar_section.dart';
import '../sync/review_workflow_service.dart';

class AppShellState extends Equatable {
  final SidebarSection activeSection;
  final List<AuditEntity> savedAudits;
  final bool isLoadingAudits;
  final int unreadNotifications;

  const AppShellState({
    this.activeSection = SidebarSection.home,
    this.savedAudits = const [],
    this.isLoadingAudits = false,
    this.unreadNotifications = 0,
  });

  AppShellState copyWith({
    SidebarSection? activeSection,
    List<AuditEntity>? savedAudits,
    bool? isLoadingAudits,
    int? unreadNotifications,
  }) {
    return AppShellState(
      activeSection: activeSection ?? this.activeSection,
      savedAudits: savedAudits ?? this.savedAudits,
      isLoadingAudits: isLoadingAudits ?? this.isLoadingAudits,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    );
  }

  @override
  List<Object?> get props => [
    activeSection,
    savedAudits,
    isLoadingAudits,
    unreadNotifications,
  ];
}

/// Owns the shell-level state shared by the auditor and manager dashboards:
/// active sidebar section, saved audits list and unread notifications count.
class AppShellCubit extends Cubit<AppShellState> {
  final String username;
  final bool isManager;
  final Future<List<AuditEntity>> Function() loadSavedAudits;
  Timer? _notificationsTimer;

  AppShellCubit({
    required this.username,
    required this.isManager,
    required this.loadSavedAudits,
  }) : super(const AppShellState());

  Future<void> initialize({bool loadAudits = false}) async {
    if (loadAudits) {
      unawaited(loadAuditsList());
    }
    unawaited(loadUnreadCount());
    _notificationsTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => loadUnreadCount(),
    );
  }

  @override
  Future<void> close() {
    _notificationsTimer?.cancel();
    return super.close();
  }

  Future<void> loadAuditsList() async {
    emit(state.copyWith(isLoadingAudits: true));
    try {
      final audits = await loadSavedAudits();
      if (isClosed) return;
      emit(state.copyWith(savedAudits: audits, isLoadingAudits: false));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isLoadingAudits: false));
      }
    }
  }

  Future<void> loadUnreadCount() async {
    try {
      final count = await ReviewWorkflowService.instance.getUnreadCount(
        username: username,
        isManager: isManager,
      );
      if (!isClosed) {
        emit(state.copyWith(unreadNotifications: count));
      }
    } catch (_) {}
  }

  void selectSection(SidebarSection section) {
    if (state.activeSection == section) return;
    emit(state.copyWith(activeSection: section));
  }
}
