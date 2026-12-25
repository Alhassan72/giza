import 'dart:math';

import 'package:shelf/shelf.dart';

import '../db/server_database.dart';
import 'json_response.dart';

/// Manages server-side Bearer session tokens stored in SQLite.
class AuthService {
  AuthService._();

  static final Random _random = Random.secure();

  static String createSession(
    ServerDatabase serverDb, {
    required int userId,
    required String username,
    required String role,
  }) {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final token = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    serverDb.db.execute(
      '''
      INSERT INTO sessions (token, user_id, username, role, created_at)
      VALUES (?, ?, ?, ?, ?)
      ''',
      [token, userId, username, role, DateTime.now().toIso8601String()],
    );
    return token;
  }

  static void revokeToken(ServerDatabase serverDb, String token) {
    serverDb.db.execute('DELETE FROM sessions WHERE token = ?', [token]);
  }

  static String? extractBearerToken(Request request) {
    final auth = request.headers['authorization'] ?? '';
    if (!auth.toLowerCase().startsWith('bearer ')) return null;
    final token = auth.substring(7).trim();
    return token.isEmpty ? null : token;
  }

  static Map<String, dynamic>? getSession(Request request) {
    final raw = request.context['session'];
    return raw is Map<String, dynamic> ? raw : null;
  }

  static bool isManager(Request request) => getSession(request)?['role'] == 'manager';

  static Middleware middleware(ServerDatabase serverDb) {
    const publicPaths = {'api/health', 'api/login'};
    return (Handler inner) {
      return (Request request) async {
        final path = request.url.path;
        if (publicPaths.contains(path)) {
          return inner(request);
        }
        final token = extractBearerToken(request);
        if (token == null) {
          return jsonError('Authentication required', status: 401);
        }
        final rows = serverDb.db.select(
          'SELECT token, user_id, username, role FROM sessions WHERE token = ? LIMIT 1',
          [token],
        );
        if (rows.isEmpty) {
          return jsonError('Invalid or expired session', status: 401);
        }
        final session = rowToMap(rows.first);
        return inner(request.change(context: {'session': session}));
      };
    };
  }
}
