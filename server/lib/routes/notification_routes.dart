import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../db/server_database.dart';
import '../utils/json_response.dart';

const String _managersRecipient = '__MANAGERS__';

Router notificationRoutes(ServerDatabase serverDb) {
  final router = Router();

  router.get('/api/notifications', (Request request) {
    final username = request.url.queryParameters['username'] ?? '';
    final isManager = request.url.queryParameters['is_manager'] == 'true';
    final db = serverDb.db;

    final rows = isManager
        ? db.select(
            'SELECT * FROM notifications WHERE recipient_username = ? OR recipient_username = ? ORDER BY created_at DESC',
            [_managersRecipient, username],
          )
        : db.select(
            'SELECT * FROM notifications WHERE recipient_username = ? ORDER BY created_at DESC',
            [username],
          );

    return jsonOk({'notifications': rows.map(rowToMap).toList()});
  });

  router.post('/api/notifications', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final recipient = (body['recipient_username'] as String? ?? '').trim();
      if (recipient.isEmpty) {
        return jsonError('recipient_username is required', status: 400);
      }

      final createdAt = (body['created_at'] as String?)?.isNotEmpty == true
          ? body['created_at'] as String
          : DateTime.now().toIso8601String();

      serverDb.db.execute(
        '''
        INSERT INTO notifications (
          recipient_username, sender_name, title, message,
          audit_number, type, is_read, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, 0, ?)
        ''',
        [
          recipient,
          body['sender_name'] ?? '',
          body['title'] ?? '',
          body['message'] ?? '',
          body['audit_number'] ?? '',
          body['type'] ?? '',
          createdAt,
        ],
      );

      final id = serverDb.db.lastInsertRowId;
      return jsonOk({'status': 'ok', 'id': id}, status: 201);
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.post('/api/notifications/read', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final id = body['id'] as int?;
      if (id != null) {
        serverDb.db.execute('UPDATE notifications SET is_read = 1 WHERE id = ?', [id]);
      } else {
        serverDb.db.execute(
          '''
          UPDATE notifications SET is_read = 1
          WHERE created_at = ? AND recipient_username = ? AND audit_number = ? AND type = ?
          ''',
          [
            body['created_at'] ?? '',
            body['recipient_username'] ?? '',
            body['audit_number'] ?? '',
            body['type'] ?? '',
          ],
        );
      }
      return jsonOk({'status': 'ok'});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.post('/api/notifications/read-all', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final username = body['username'] as String? ?? '';
      final isManager = body['is_manager'] == true;
      if (isManager) {
        serverDb.db.execute(
          'UPDATE notifications SET is_read = 1 WHERE recipient_username = ? OR recipient_username = ?',
          [_managersRecipient, username],
        );
      } else {
        serverDb.db.execute(
          'UPDATE notifications SET is_read = 1 WHERE recipient_username = ?',
          [username],
        );
      }
      return jsonOk({'status': 'ok'});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  return router;
}
