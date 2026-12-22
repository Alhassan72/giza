import '../../../../core/database/app_database.dart';
import '../../../../core/sync/api_client.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../../../shared/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel?> authenticate({
    required String username,
    required String password,
  });

  Future<void> saveSessionUserId(int userId);
  Future<UserModel?> getSavedSessionUser();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final AppDatabase database;
  final ServerSyncService? syncService;

  static const _sessionKey = 'logged_in_user_id';

  const AuthLocalDataSourceImpl(this.database, [this.syncService]);

  @override
  Future<UserModel?> authenticate({
    required String username,
    required String password,
  }) async {
    await syncService?.pullConfigFromServer();

    if (syncService != null) {
      final serverUrl = await syncService!.getServerUrl();
      final res = await ApiClient.instance.postJson(serverUrl, '/api/login', {
        'username': username,
        'password': password,
      });
      final userMap = res?['user'] as Map<String, dynamic>?;
      if (userMap != null) {
        final user = UserModel.fromMap(userMap);
        await saveSessionUserId(user.id);
        return user;
      }
    }

    final db = await database.database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final user = UserModel.fromMap(rows.first);
    await saveSessionUserId(user.id);
    return user;
  }

  @override
  Future<void> saveSessionUserId(int userId) async {
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_sessionKey, '$userId'],
    );
  }

  @override
  Future<UserModel?> getSavedSessionUser() async {
    final db = await database.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_sessionKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final userId = int.tryParse(rows.first['value'] as String);
    if (userId == null) return null;

    final userRows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (userRows.isEmpty) return null;
    return UserModel.fromMap(userRows.first);
  }

  @override
  Future<void> clearSession() async {
    final db = await database.database;
    await db.delete('app_settings', where: 'key = ?', whereArgs: [_sessionKey]);
  }
}
