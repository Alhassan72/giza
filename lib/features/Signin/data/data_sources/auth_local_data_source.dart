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

  const AuthLocalDataSourceImpl(this.database, [this.syncService]);

  @override
  Future<UserModel?> authenticate({
    required String username,
    required String password,
  }) async {
    if (syncService == null) return null;

    final serverUrl = await syncService!.getServerUrl();
    final res = await ApiClient.instance.postJson(serverUrl, '/api/login', {
      'username': username,
      'password': password,
    });
    final userMap = res?['user'] as Map<String, dynamic>?;
    final token = res?['token'] as String?;
    if (userMap == null || token == null || token.isEmpty) return null;

    ApiClient.instance.setAuthToken(token);
    await syncService!.pullConfigFromServer();
    return UserModel.fromMap(userMap);
  }

  @override
  Future<void> saveSessionUserId(int userId) async {}

  @override
  Future<UserModel?> getSavedSessionUser() async => null;

  @override
  Future<void> clearSession() async {
    if (syncService != null) {
      final serverUrl = await syncService!.getServerUrl();
      await ApiClient.instance.postJson(serverUrl, '/api/logout', const {});
    }
    ApiClient.instance.clearAuthToken();
  }
}
