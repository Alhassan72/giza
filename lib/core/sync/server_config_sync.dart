import '../database/app_database.dart';
import 'api_client.dart';

class ServerConfigSync {
  final AppDatabase database;

  const ServerConfigSync(this.database);

  static const _serverUrlKey = 'server_api_url';
  static const _auditCycleKey = 'current_audit_cycle';
  static const _configDirtyKey = 'config_dirty';
  static const defaultServerUrl = 'http://127.0.0.1:8080';
  static const defaultCycle = '2026-H1';

  Future<String> getServerUrl() async {
    final db = await database.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_serverUrlKey],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      final val = (rows.first['value'] as String).trim();
      if (val.startsWith('http://') || val.startsWith('https://')) {
        return ApiClient.normalizeBaseUrl(val);
      }
    }
    await setServerUrl(defaultServerUrl);
    return defaultServerUrl;
  }

  Future<void> setServerUrl(String url) async {
    final normalized = ApiClient.normalizeBaseUrl(url);
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_serverUrlKey, normalized.isEmpty ? defaultServerUrl : normalized],
    );
  }

  Future<String> getCurrentCycle() async {
    final db = await database.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_auditCycleKey],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first['value'] as String : defaultCycle;
  }

  Future<void> setCurrentCycle(String cycle) async {
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_auditCycleKey, cycle.trim()],
    );
  }

  Future<void> markConfigDirty() async {
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_configDirtyKey, '1'],
    );
  }

  Future<bool> _isConfigDirty() async {
    final db = await database.database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_configDirtyKey],
      limit: 1,
    );
    return rows.isNotEmpty && rows.first['value'] == '1';
  }

  Future<void> _clearConfigDirty() async {
    final db = await database.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)',
      [_configDirtyKey, '0'],
    );
  }

  Future<bool> testConnection([String? customUrl]) async {
    final url = ApiClient.normalizeBaseUrl(customUrl ?? await getServerUrl());
    if (url.isEmpty) return false;
    return ApiClient.instance.checkHealth(url);
  }

  Future<void> pushConfigToServer() async {
    await markConfigDirty();
    try {
      final url = await getServerUrl();
      final db = await database.database;
      final payload = {
        'audit_cycle': await getCurrentCycle(),
        'users': await db.query('users', orderBy: 'id ASC'),
        'departments': await db.query('departments', orderBy: 'id ASC'),
        'processes': await db.query('processes', orderBy: 'id ASC'),
      };

      final res = await ApiClient.instance.postJson(
        url,
        '/api/config/sync',
        payload,
      );
      if (res != null) {
        await _clearConfigDirty();
      }
    } catch (_) {}
  }

  Future<void> pullConfigFromServer() async {
    try {
      if (await _isConfigDirty()) {
        await pushConfigToServer();
        if (await _isConfigDirty()) return;
      }

      final url = await getServerUrl();
      final data = await ApiClient.instance.getJson(url, '/api/config');
      if (data == null) return;

      final cycle = data['audit_cycle'] as String?;
      if (cycle != null && cycle.isNotEmpty) {
        await setCurrentCycle(cycle);
      }

      final db = await database.database;
      await db.transaction((txn) async {
        final users = (data['users'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        if (users.isNotEmpty) {
          await txn.delete('users');
          for (final u in users) {
            await txn.insert('users', {
              'id': u['id'],
              'username': u['username'],
              'password': u['password'],
              'full_name': u['full_name'],
              'role': u['role'],
              'title': u['title'],
            });
          }
        }

        final departments = (data['departments'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        if (departments.isNotEmpty) {
          await txn.delete('processes');
          await txn.delete('departments');
          for (final d in departments) {
            await txn.insert('departments', {
              'id': d['id'],
              'name': d['name'],
              'icon_key': d['icon_key'],
            });
          }
        }

        final processes = (data['processes'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        if (processes.isNotEmpty) {
          for (final pr in processes) {
            await txn.insert('processes', {
              'id': pr['id'],
              'department_id': pr['department_id'],
              'name': pr['name'],
              'code': pr['code'],
              'description': pr['description'],
            });
          }
        }
      });
    } catch (_) {}
  }
}
