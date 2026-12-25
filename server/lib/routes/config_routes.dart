import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../db/server_database.dart';
import '../utils/auth_service.dart';
import '../utils/json_response.dart';
import '../utils/password_helper.dart';

Router configRoutes(ServerDatabase serverDb) {
  final router = Router();

  router.post('/api/login', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final username = (body['username'] as String? ?? '').trim();
      final password = (body['password'] as String? ?? '').trim();
      if (username.isEmpty || password.isEmpty) {
        return jsonError('Username and password are required', status: 400);
      }
      final rows = serverDb.db.select(
        'SELECT * FROM users WHERE username = ? LIMIT 1',
        [username],
      );
      if (rows.isEmpty) {
        return jsonError('Invalid credentials', status: 401);
      }
      final userRow = rowToMap(rows.first);
      final storedPassword = (userRow['password'] as String?) ?? '';
      if (!PasswordHelper.verify(password, storedPassword)) {
        return jsonError('Invalid credentials', status: 401);
      }

      if (!PasswordHelper.isHashed(storedPassword)) {
        serverDb.db.execute(
          'UPDATE users SET password = ? WHERE id = ?',
          [PasswordHelper.hash(password), userRow['id']],
        );
      }

      userRow.remove('password');
      final token = AuthService.createSession(
        serverDb,
        userId: userRow['id'] as int,
        username: userRow['username'] as String,
        role: userRow['role'] as String,
      );
      return jsonOk({'user': userRow, 'token': token});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.post('/api/logout', (Request request) {
    final token = AuthService.extractBearerToken(request);
    if (token != null) AuthService.revokeToken(serverDb, token);
    return jsonOk({'status': 'ok'});
  });

  router.get('/api/config', (Request request) {
    final db = serverDb.db;
    return jsonOk({
      'audit_cycle': serverDb.getSetting('audit_cycle', ServerDatabase.defaultCycle),
      'users': db
          .select('SELECT id, username, full_name, role, title FROM users ORDER BY id ASC')
          .map(rowToMap)
          .toList(),
      'departments':
          db.select('SELECT * FROM departments ORDER BY id ASC').map(rowToMap).toList(),
      'processes':
          db.select('SELECT * FROM processes ORDER BY id ASC').map(rowToMap).toList(),
    });
  });

  router.post('/api/config/sync', (Request request) async {
    if (!AuthService.isManager(request)) {
      return jsonError('Manager role required', status: 403);
    }
    try {
      final body = await readJsonBody(request);
      final db = serverDb.db;
      serverDb.transaction(() {
        final cycle = body['audit_cycle'] as String?;
        if (cycle != null && cycle.trim().isNotEmpty) {
          serverDb.setSetting('audit_cycle', cycle.trim());
        }

        final users = (body['users'] as List<dynamic>?)?.cast<Map<String, dynamic>>();
        if (users != null) {
          final existingPwdByUsername = <String, String>{};
          for (final r in db.select('SELECT username, password FROM users')) {
            existingPwdByUsername[r['username'] as String] =
                (r['password'] as String?) ?? '';
          }

          db.execute('DELETE FROM users');
          final stmt = db.prepare(
            'INSERT INTO users (id, username, password, full_name, role, title) VALUES (?, ?, ?, ?, ?, ?)',
          );
          for (final u in users) {
            final username = (u['username'] as String? ?? '').trim();
            final incomingPwd = (u['password'] as String? ?? '').trim();
            final existingPwd = existingPwdByUsername[username] ?? '';
            final finalPwd = incomingPwd.isNotEmpty
                ? (PasswordHelper.isHashed(incomingPwd)
                    ? incomingPwd
                    : PasswordHelper.hash(incomingPwd))
                : existingPwd;
            stmt.execute([
              u['id'],
              username,
              finalPwd,
              u['full_name'],
              u['role'],
              u['title'],
            ]);
          }
          stmt.dispose();
        }

        final departments =
            (body['departments'] as List<dynamic>?)?.cast<Map<String, dynamic>>();
        if (departments != null) {
          db.execute('DELETE FROM processes');
          db.execute('DELETE FROM departments');
          final stmt = db.prepare(
            'INSERT INTO departments (id, name, icon_key) VALUES (?, ?, ?)',
          );
          for (final d in departments) {
            stmt.execute([d['id'], d['name'], d['icon_key'] ?? 'apartment']);
          }
          stmt.dispose();
        }

        final processes =
            (body['processes'] as List<dynamic>?)?.cast<Map<String, dynamic>>();
        if (processes != null) {
          if (departments == null) {
            db.execute('DELETE FROM processes');
          }
          final stmt = db.prepare(
            'INSERT INTO processes (id, department_id, name, code, description) VALUES (?, ?, ?, ?, ?)',
          );
          for (final pr in processes) {
            stmt.execute([
              pr['id'],
              pr['department_id'],
              pr['name'],
              pr['code'],
              pr['description'] ?? '',
            ]);
          }
          stmt.dispose();
        }
      });
      return jsonOk({'status': 'ok'});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  return router;
}
