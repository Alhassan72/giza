import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/data_sources/manager_local_data_source.dart';
import 'manager_dashboard_state.dart';

class ManagerDashboardCubit extends Cubit<ManagerDashboardState> {
  final ManagerLocalDataSource dataSource;
  Timer? _pollingTimer;

  ManagerDashboardCubit({required this.dataSource})
    : super(const ManagerDashboardInitial());

  Future<void> loadAll({bool silent = false}) async {
    if (!silent && state is! ManagerDashboardLoaded) {
      emit(const ManagerDashboardLoading());
    }
    try {
      final audits = await dataSource.fetchAllAudits();
      final users = await dataSource.getUsers();
      final departments = await dataSource.getDepartmentsWithProcesses();
      final cycle = await dataSource.getCurrentCycle();

      final prev = state;
      emit(
        ManagerDashboardLoaded(
          audits: audits,
          users: users,
          departments: departments,
          currentCycle: cycle,
          searchQuery: prev is ManagerDashboardLoaded ? prev.searchQuery : '',
          statusFilter: prev is ManagerDashboardLoaded
              ? prev.statusFilter
              : 'all',
        ),
      );
      _startAutoRefresh();
    } catch (_) {
      if (!silent) {
        emit(const ManagerDashboardError('تعذر تحميل بيانات لوحة المدير'));
      }
    }
  }

  void _startAutoRefresh() {
    _pollingTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => loadAll(silent: true),
    );
  }

  void updateFilters({String? searchQuery, String? statusFilter}) {
    final current = state;
    if (current is! ManagerDashboardLoaded) return;
    emit(
      current.copyWith(
        searchQuery: searchQuery,
        statusFilter: statusFilter,
        clearFeedback: true,
      ),
    );
  }

  Future<void> addUser({
    required String username,
    required String password,
    required String fullName,
    required String role,
    required String title,
  }) async {
    try {
      await dataSource.addUser(
        username: username,
        password: password,
        fullName: fullName,
        role: role,
        title: title,
      );
      await loadAll(silent: true);
      _emitFeedback('تم إضافة المستخدم ومزامنته مع السيرفر بنجاح');
    } catch (_) {
      _emitFeedback(
        'تعذر إضافة المستخدم (تأكد من عدم تكرار اسم المستخدم)',
        isError: true,
      );
    }
  }

  Future<void> updateUser({
    required int id,
    required String username,
    String? newPassword,
    required String fullName,
    required String role,
    required String title,
  }) async {
    try {
      await dataSource.updateUser(
        id: id,
        username: username,
        newPassword: newPassword,
        fullName: fullName,
        role: role,
        title: title,
      );
      await loadAll(silent: true);
      _emitFeedback('تم تحديث بيانات المستخدم ومزامنتها بنجاح');
    } catch (_) {
      _emitFeedback('تعذر تحديث بيانات المستخدم', isError: true);
    }
  }

  Future<void> deleteUser(int id) async {
    await dataSource.deleteUser(id);
    await loadAll(silent: true);
    _emitFeedback('تم حذف المستخدم بنجاح');
  }

  Future<void> addDepartment(String name) async {
    if (name.trim().isEmpty) return;
    await dataSource.addDepartment(name);
    await loadAll(silent: true);
    _emitFeedback('تم إضافة الإدارة بنجاح');
  }

  Future<void> deleteDepartment(int deptId) async {
    final ok = await dataSource.deleteDepartment(deptId);
    await loadAll(silent: true);
    if (!ok) {
      _emitFeedback('لا يمكن حذف إدارة مرتبطة بمراجعات سابقة', isError: true);
    } else {
      _emitFeedback('تم حذف الإدارة بنجاح');
    }
  }

  Future<void> addProcess({
    required int departmentId,
    required String name,
    required String code,
    required String description,
  }) async {
    await dataSource.addProcess(
      departmentId: departmentId,
      name: name,
      code: code,
      description: description,
    );
    await loadAll(silent: true);
    _emitFeedback('تم إضافة العملية بنجاح');
  }

  Future<void> deleteProcess(int processId) async {
    await dataSource.deleteProcess(processId);
    await loadAll(silent: true);
    _emitFeedback('تم حذف العملية بنجاح');
  }

  Future<void> releaseAuditLock(String auditNumber) async {
    final ok = await dataSource.releaseAuditLock(auditNumber);
    await loadAll(silent: true);
    _emitFeedback(
      ok
          ? 'تم فك حجز المراجعة $auditNumber بنجاح'
          : 'تعذر فك حجز المراجعة (تأكد أنها ليست معتمدة ومغلقة)',
      isError: !ok,
    );
  }

  Future<void> toggleAuditStatus(
    String auditNumber, {
    required bool reopen,
  }) async {
    final ok = await dataSource.toggleAuditStatus(auditNumber, reopen: reopen);
    await loadAll(silent: true);
    _emitFeedback(
      ok
          ? (reopen
                ? 'تم فتح المراجعة $auditNumber للتعديل مع الاحتفاظ بالبيانات السابقة'
                : 'تم إغلاق المراجعة $auditNumber كمعتمدة')
          : 'تعذر تحديث حالة المراجعة',
      isError: !ok,
    );
  }

  Future<void> startNewCycle(String cycleName) async {
    if (cycleName.trim().isEmpty) return;
    await dataSource.startNewAuditCycle(cycleName);
    await loadAll(silent: true);
    _emitFeedback('تم فتح دورة مراجعة جديدة: $cycleName');
  }

  void _emitFeedback(String msg, {bool isError = false}) {
    final current = state;
    if (current is! ManagerDashboardLoaded) return;
    emit(current.copyWith(feedbackMessage: msg, isErrorFeedback: isError));
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
