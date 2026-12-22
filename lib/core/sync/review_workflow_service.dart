import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database/app_database.dart';
import 'api_client.dart';
import 'review_workflow_models.dart';
import 'server_audit_sync.dart';
import 'server_config_sync.dart';

class ReviewWorkflowService {
  ReviewWorkflowService._();

  static final ReviewWorkflowService instance = ReviewWorkflowService._();

  static const String managersRecipient = '__MANAGERS__';

  AppDatabase get _db => AppDatabase.instance;
  ServerConfigSync get _configSync => ServerConfigSync(_db);
  ServerAuditSync get _auditSync => ServerAuditSync(_db, _configSync);

  Future<Map<String, ReviewNote>> loadNotes(
    int auditId,
    String pageType,
  ) async {
    final db = await _db.database;
    final rows = await db.query(
      'review_notes',
      where: 'audit_id = ? AND page_type = ?',
      whereArgs: [auditId, pageType],
    );
    return {
      for (final r in rows) (r['field_key'] as String): ReviewNote.fromMap(r),
    };
  }

  Future<void> saveFieldNote({
    required int auditId,
    required String auditNumber,
    required String pageType,
    required String fieldKey,
    required String fieldLabel,
    required String note,
    required String authorName,
  }) async {
    final db = await _db.database;
    final nowIso = DateTime.now().toIso8601String();
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      await db.delete(
        'review_notes',
        where: 'audit_id = ? AND page_type = ? AND field_key = ?',
        whereArgs: [auditId, pageType, fieldKey],
      );
    } else {
      await db.insert('review_notes', {
        'audit_id': auditId,
        'audit_number': auditNumber,
        'page_type': pageType,
        'field_key': fieldKey,
        'field_label': fieldLabel,
        'note': trimmed,
        'author_name': authorName,
        'created_at': nowIso,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await db.update(
      'audits',
      {'updated_at': nowIso},
      where: 'id = ?',
      whereArgs: [auditId],
    );
    await _auditSync.pushAuditToServer(auditId);
  }

  Future<bool> hasAnyNotes(int auditId) async {
    final db = await _db.database;
    final rows = await db.query(
      'review_notes',
      columns: ['id'],
      where: 'audit_id = ?',
      whereArgs: [auditId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> updateAuditStatusAndSync({
    required int auditId,
    required String status,
  }) async {
    final db = await _db.database;
    await db.update(
      'audits',
      {'status': status, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [auditId],
    );
    await _auditSync.pushAuditToServer(auditId);
  }

  Future<void> sendNotification({
    required String recipientUsername,
    required String senderName,
    required String title,
    required String message,
    required String auditNumber,
    required String type,
  }) async {
    final db = await _db.database;
    final nowIso = DateTime.now().toIso8601String();
    final notif = AppNotification(
      recipientUsername: recipientUsername,
      senderName: senderName,
      title: title,
      message: message,
      auditNumber: auditNumber,
      type: type,
      isRead: false,
      createdAt: nowIso,
    );

    await db.insert('notifications', notif.toMap());

    try {
      final serverUrl = await _configSync.getServerUrl();
      await ApiClient.instance.postJson(
        serverUrl,
        '/api/notifications',
        notif.toMap(),
      );
    } catch (_) {}
  }

  Future<void> _pullServerNotifications({
    required String username,
    required bool isManager,
  }) async {
    try {
      final serverUrl = await _configSync.getServerUrl();
      final data = await ApiClient.instance.getJson(
        serverUrl,
        '/api/notifications?username=${Uri.encodeQueryComponent(username)}&is_manager=$isManager',
      );
      if (data == null) return;

      final db = await _db.database;
      final list = (data['notifications'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      for (final item in list) {
        final createdAt = (item['created_at'] as String?) ?? '';
        final recipient = (item['recipient_username'] as String?) ?? '';
        final auditNumber = (item['audit_number'] as String?) ?? '';
        final type = (item['type'] as String?) ?? '';
        if (createdAt.isEmpty || recipient.isEmpty) continue;

        final existing = await db.query(
          'notifications',
          columns: ['id', 'is_read'],
          where:
              'created_at = ? AND recipient_username = ? AND audit_number = ? AND type = ?',
          whereArgs: [createdAt, recipient, auditNumber, type],
          limit: 1,
        );
        final serverRead = (item['is_read'] as int? ?? 0) == 1;
        if (existing.isEmpty) {
          final map = Map<String, dynamic>.from(item)..remove('id');
          map['is_read'] = serverRead ? 1 : 0;
          await db.insert('notifications', map);
        } else if (serverRead && (existing.first['is_read'] as int? ?? 0) == 0) {
          await db.update(
            'notifications',
            {'is_read': 1},
            where: 'id = ?',
            whereArgs: [existing.first['id']],
          );
        }
      }
    } catch (_) {}
  }

  Future<List<AppNotification>> loadNotifications({
    required String username,
    required bool isManager,
  }) async {
    await _pullServerNotifications(username: username, isManager: isManager);
    final db = await _db.database;
    final rows = isManager
        ? await db.query(
            'notifications',
            where: 'recipient_username = ? OR recipient_username = ?',
            whereArgs: [managersRecipient, username],
            orderBy: 'created_at DESC',
          )
        : await db.query(
            'notifications',
            where: 'recipient_username = ?',
            whereArgs: [username],
            orderBy: 'created_at DESC',
          );
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<int> getUnreadCount({
    required String username,
    required bool isManager,
  }) async {
    await _pullServerNotifications(username: username, isManager: isManager);
    final db = await _db.database;
    final rows = isManager
        ? await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM notifications WHERE is_read = 0 AND (recipient_username = ? OR recipient_username = ?)',
            [managersRecipient, username],
          )
        : await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM notifications WHERE is_read = 0 AND recipient_username = ?',
            [username],
          );
    return (rows.first['cnt'] as int?) ?? 0;
  }

  Future<void> markAsRead(int notificationId) async {
    final db = await _db.database;
    final rows = await db.query(
      'notifications',
      where: 'id = ?',
      whereArgs: [notificationId],
      limit: 1,
    );
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [notificationId],
    );
    if (rows.isNotEmpty) {
      try {
        final serverUrl = await _configSync.getServerUrl();
        final r = rows.first;
        await ApiClient.instance.postJson(
          serverUrl,
          '/api/notifications/read',
          {
            'created_at': r['created_at'],
            'recipient_username': r['recipient_username'],
            'audit_number': r['audit_number'],
            'type': r['type'],
          },
        );
      } catch (_) {}
    }
  }

  Future<void> markAllAsRead({
    required String username,
    required bool isManager,
  }) async {
    final db = await _db.database;
    if (isManager) {
      await db.update(
        'notifications',
        {'is_read': 1},
        where: 'recipient_username = ? OR recipient_username = ?',
        whereArgs: [managersRecipient, username],
      );
    } else {
      await db.update(
        'notifications',
        {'is_read': 1},
        where: 'recipient_username = ?',
        whereArgs: [username],
      );
    }

    try {
      final serverUrl = await _configSync.getServerUrl();
      await ApiClient.instance.postJson(
        serverUrl,
        '/api/notifications/read-all',
        {'username': username, 'is_manager': isManager},
      );
    } catch (_) {}
  }

  Future<void> submitAuditForManager({
    required int auditId,
    required String auditNumber,
    required String processName,
    required String senderName,
    required bool wasRevision,
  }) async {
    await updateAuditStatusAndSync(auditId: auditId, status: 'تحت الانتظار');
    await sendNotification(
      recipientUsername: managersRecipient,
      senderName: senderName,
      title: wasRevision
          ? 'تعديل مراجعة بعد إعادة النظر'
          : 'مراجعة جديدة تحت الانتظار',
      message: wasRevision
          ? 'قام $senderName بتعديل وإرسال المراجعة رقم $auditNumber ($processName).'
          : 'قام $senderName بإرسال المراجعة رقم $auditNumber ($processName) للمراجعة والاعتماد.',
      auditNumber: auditNumber,
      type: wasRevision ? 'audit_resubmitted' : 'audit_submitted',
    );
  }

  Future<void> requestAuditRevision({
    required int auditId,
    required String auditNumber,
    required String processName,
    required String auditorUsername,
    required String auditorName,
    required String managerName,
  }) async {
    await updateAuditStatusAndSync(auditId: auditId, status: 'تحتاج إعادة نظر');
    final recipient = auditorUsername.isNotEmpty
        ? auditorUsername
        : auditorName;
    await sendNotification(
      recipientUsername: recipient,
      senderName: managerName,
      title: 'مطلوب إعادة النظر في المراجعة',
      message:
          'أضاف المدير $managerName ملاحظات على المراجعة رقم $auditNumber ($processName). يرجى المراجعة والتعديل.',
      auditNumber: auditNumber,
      type: 'revision_requested',
    );
  }

  Future<void> approveAndCloseAudit({
    required int auditId,
    required String auditNumber,
    required String processName,
    required String auditorUsername,
    required String auditorName,
    required String managerName,
  }) async {
    await updateAuditStatusAndSync(auditId: auditId, status: 'تمت الموافقة');
    final recipient = auditorUsername.isNotEmpty
        ? auditorUsername
        : auditorName;
    await sendNotification(
      recipientUsername: recipient,
      senderName: managerName,
      title: 'تمت الموافقة على المراجعة',
      message:
          'وافق المدير $managerName على المراجعة رقم $auditNumber ($processName) وتم إغلاقها.',
      auditNumber: auditNumber,
      type: 'audit_approved',
    );
  }
}
