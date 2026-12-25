import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/entities/audit_entity.dart';
import '../navigation/sidebar_section.dart';
import '../sync/review_workflow_models.dart';
import '../sync/review_workflow_service.dart';

class AppShellState extends Equatable {
  final SidebarSection activeSection;
  final List<AuditEntity> savedAudits;
  final bool isLoadingAudits;
  final int unreadNotifications;
  final String? latestNotificationTitle;
  final String? latestNotificationMessage;
  final int notificationAlertVersion;

  const AppShellState({
    this.activeSection = SidebarSection.home,
    this.savedAudits = const [],
    this.isLoadingAudits = false,
    this.unreadNotifications = 0,
    this.latestNotificationTitle,
    this.latestNotificationMessage,
    this.notificationAlertVersion = 0,
  });

  AppShellState copyWith({
    SidebarSection? activeSection,
    List<AuditEntity>? savedAudits,
    bool? isLoadingAudits,
    int? unreadNotifications,
    String? latestNotificationTitle,
    String? latestNotificationMessage,
    int? notificationAlertVersion,
  }) {
    return AppShellState(
      activeSection: activeSection ?? this.activeSection,
      savedAudits: savedAudits ?? this.savedAudits,
      isLoadingAudits: isLoadingAudits ?? this.isLoadingAudits,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      latestNotificationTitle:
          latestNotificationTitle ?? this.latestNotificationTitle,
      latestNotificationMessage:
          latestNotificationMessage ?? this.latestNotificationMessage,
      notificationAlertVersion:
          notificationAlertVersion ?? this.notificationAlertVersion,
    );
  }

  @override
  List<Object?> get props => [
    activeSection,
    savedAudits,
    isLoadingAudits,
    unreadNotifications,
    latestNotificationTitle,
    latestNotificationMessage,
    notificationAlertVersion,
  ];
}

/// Owns the shell-level state shared by the auditor and manager dashboards:
/// active sidebar section, saved audits list, unread count and toast alerts.
class AppShellCubit extends Cubit<AppShellState> {
  final String username;
  final bool isManager;
  final Future<List<AuditEntity>> Function() loadSavedAudits;
  final Set<String> _seenNotificationKeys = {};
  bool _notificationsInitialized = false;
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

  String _notifKey(AppNotification n) =>
      '${n.createdAt}|${n.recipientUsername}|${n.auditNumber}|${n.type}';

  Future<void> loadUnreadCount() async {
    try {
      final list = await ReviewWorkflowService.instance.loadNotifications(
        username: username,
        isManager: isManager,
      );
      if (isClosed) return;

      final unread = list.where((n) => !n.isRead).toList();
      String? alertTitle;
      String? alertMessage;

      if (!_notificationsInitialized) {
        _notificationsInitialized = true;
        for (final n in list) {
          _seenNotificationKeys.add(_notifKey(n));
        }
        if (unread.isNotEmpty) {
          if (unread.length == 1) {
            alertTitle = unread.first.title;
            alertMessage = unread.first.message;
          } else {
            alertTitle = 'لديك ${unread.length} إشعارات غير مقروءة';
            alertMessage = unread.first.title;
          }
        }
      } else {
        final newlyArrived = <AppNotification>[];
        for (final n in unread) {
          final key = _notifKey(n);
          if (_seenNotificationKeys.add(key)) {
            newlyArrived.add(n);
          }
        }
        for (final n in list) {
          _seenNotificationKeys.add(_notifKey(n));
        }
        if (newlyArrived.isNotEmpty) {
          alertTitle = newlyArrived.first.title;
          alertMessage = newlyArrived.first.message;
        }
      }

      emit(
        state.copyWith(
          unreadNotifications: unread.length,
          latestNotificationTitle: alertTitle,
          latestNotificationMessage: alertMessage,
          notificationAlertVersion: alertTitle != null
              ? state.notificationAlertVersion + 1
              : state.notificationAlertVersion,
        ),
      );
    } catch (_) {}
  }

  void selectSection(SidebarSection section) {
    if (state.activeSection == section) return;
    emit(state.copyWith(activeSection: section));
  }
}
