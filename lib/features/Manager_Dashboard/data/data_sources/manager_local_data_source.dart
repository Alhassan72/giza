import '../../../../core/database/app_database.dart';
import '../../../../core/sync/server_sync_models.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../../../shared/models/department_model.dart';
import '../../../../shared/models/process_model.dart';
import '../../../../shared/entities/department_entity.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/entities/user_entity.dart';

class ManagerLocalDataSource {
  final AppDatabase database;
  final ServerSyncService syncService;

  const ManagerLocalDataSource(this.database, this.syncService);

  Future<List<ServerAuditSummary>> fetchAllAudits() {
    return syncService.loadAllAuditsForManager();
  }

  Future<bool> releaseAuditLock(String auditNumber) {
    return syncService.releaseAuditLock(auditNumber);
  }

  Future<bool> toggleAuditStatus(String auditNumber, {required bool reopen}) {
    return syncService.toggleAuditStatus(auditNumber, reopen: reopen);
  }

  Future<String> getCurrentCycle() => syncService.getCurrentCycle();

  Future<void> startNewAuditCycle(String newCycle) async {
    await syncService.setCurrentCycle(newCycle);
    await syncService.pushConfigToServer();
  }

  Future<List<UserEntity>> getUsers() async {
    final db = await database.database;
    final rows = await db.query('users', orderBy: 'id ASC');
    return rows.map(UserModel.fromMap).toList();
  }

  Future<void> addUser({
    required String username,
    required String password,
    required String fullName,
    required String role,
    required String title,
  }) async {
    final db = await database.database;
    await db.insert('users', {
      'username': username.trim(),
      'password': password.trim(),
      'full_name': fullName.trim(),
      'role': role,
      'title': title.trim(),
    });
    await syncService.pushConfigToServer();
  }

  Future<void> updateUser({
    required int id,
    required String username,
    String? newPassword,
    required String fullName,
    required String role,
    required String title,
  }) async {
    final db = await database.database;
    final data = <String, dynamic>{
      'username': username.trim(),
      'full_name': fullName.trim(),
      'role': role,
      'title': title.trim(),
    };
    if (newPassword != null && newPassword.trim().isNotEmpty) {
      data['password'] = newPassword.trim();
    }
    await db.update('users', data, where: 'id = ?', whereArgs: [id]);
    await syncService.pushConfigToServer();
  }

  Future<void> deleteUser(int userId) async {
    final db = await database.database;
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
    await syncService.pushConfigToServer();
  }

  Future<List<DepartmentEntity>> getDepartmentsWithProcesses() async {
    final db = await database.database;
    final deptRows = await db.query('departments', orderBy: 'id ASC');
    final procRows = await db.query('processes', orderBy: 'id ASC');
    final byDept = <int, List<ProcessModel>>{};
    for (final row in procRows) {
      final proc = ProcessModel.fromMap(row);
      byDept.putIfAbsent(proc.departmentId, () => []).add(proc);
    }
    return deptRows
        .map((d) => DepartmentModel.fromMap(d, byDept[d['id'] as int] ?? []))
        .toList();
  }

  Future<void> addDepartment(String name) async {
    final db = await database.database;
    await db.insert('departments', {
      'name': name.trim(),
      'icon_key': 'apartment',
    });
    await syncService.pushConfigToServer();
  }

  Future<bool> deleteDepartment(int deptId) async {
    final db = await database.database;
    final linked = await db.query(
      'audits',
      columns: ['id'],
      where: 'department_id = ?',
      whereArgs: [deptId],
      limit: 1,
    );
    if (linked.isNotEmpty) return false;
    await db.delete('departments', where: 'id = ?', whereArgs: [deptId]);
    await syncService.pushConfigToServer();
    return true;
  }

  Future<void> addProcess({
    required int departmentId,
    required String name,
    required String code,
    required String description,
  }) async {
    final db = await database.database;
    await db.insert('processes', {
      'department_id': departmentId,
      'name': name.trim(),
      'code': code.trim(),
      'description': description.trim(),
    });
    await syncService.pushConfigToServer();
  }

  Future<void> deleteProcess(int processId) async {
    final db = await database.database;
    await db.delete('processes', where: 'id = ?', whereArgs: [processId]);
    await syncService.pushConfigToServer();
  }
}
