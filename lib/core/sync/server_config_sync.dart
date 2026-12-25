import 'dart:io';

import 'package:path/path.dart' as p;

import '../database/app_database.dart';
import 'api_client.dart';

class ServerConfigSync {
  final AppDatabase database;

  const ServerConfigSync(this.database);

  static const _auditCycleKey = 'current_audit_cycle';
  static const defaultServerUrl = 'http://192.168.1.9:8060';
  static const defaultCycle = '2026-H1';

  File get _serverUrlFile => File(
    p.join(p.dirname(Platform.resolvedExecutable), 'giza_server_url.txt'),
  );

  Future<String> getServerUrl() async {
    try {
      final file = _serverUrlFile;
      if (await file.exists()) {
        final raw = (await file.readAsString()).trim();
        final normalized = ApiClient.normalizeBaseUrl(raw);
        if (normalized.isNotEmpty) return normalized;
      }
    } catch (_) {}
    return defaultServerUrl;
  }

  Future<void> setServerUrl(String url) async {
    final normalized = ApiClient.normalizeBaseUrl(url);
    final value = normalized.isEmpty ? defaultServerUrl : normalized;
    try {
      await _serverUrlFile.writeAsString(value, flush: true);
    } catch (_) {}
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

  Future<bool> testConnection([String? customUrl]) async {
    final url = ApiClient.normalizeBaseUrl(customUrl ?? await getServerUrl());
    if (url.isEmpty) return false;
    return ApiClient.instance.checkHealth(url);
  }

  Future<bool> pushConfigToServer() async {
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
      return res != null;
    } catch (_) {
      return false;
    }
  }

  Future<bool> pullConfigFromServer() async {
    try {
      final url = await getServerUrl();
      final data = await ApiClient.instance.getJson(url, '/api/config');
      if (data == null) return false;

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
              'password': (u['password'] as String?) ?? '',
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
      return true;
    } catch (_) {
      return false;
    }
  }
}
