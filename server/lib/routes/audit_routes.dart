import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../db/server_database.dart';
import '../utils/auth_service.dart';
import '../utils/json_response.dart';

const Set<String> _lockingStatuses = {
  'قيد التنفيذ',
  'قائمة الأسئلة قيد التنفيذ',
  'قائمة الأسئلة مكتملة',
  'تقرير المراجعة قيد التنفيذ',
  'تحت الانتظار',
  'تحتاج إعادة نظر',
  'تمت الموافقة',
  'مكتملة',
};

Router auditRoutes(ServerDatabase serverDb) {
  final router = Router();

  router.get('/api/audits', (Request request) {
    final db = serverDb.db;
    final rows = db.select('''
      SELECT
        a.*,
        (SELECT COUNT(*) FROM question_items q WHERE q.audit_id = a.id) AS questions_count,
        (SELECT COUNT(*) FROM question_items q WHERE q.audit_id = a.id AND q.is_compliant = 0) AS non_conformities_count,
        EXISTS(SELECT 1 FROM audit_reports r WHERE r.audit_id = a.id) AS has_report
      FROM audits a
      ORDER BY a.updated_at DESC
    ''');

    final audits = rows.map((r) {
      final map = rowToMap(r);
      map['has_report'] = (r['has_report'] as int? ?? 0) == 1;
      return map;
    }).toList();

    return jsonOk({'audits': audits});
  });

  router.get('/api/audits/locked', (Request request) {
    final db = serverDb.db;
    final cycle = serverDb.getSetting('audit_cycle', ServerDatabase.defaultCycle);
    final placeholders = List.filled(_lockingStatuses.length, '?').join(', ');
    final rows = db.select(
      '''
      SELECT process_id, auditor_name, auditor_username, audit_number, status
      FROM audits
      WHERE process_id > 0 AND audit_cycle = ? AND status IN ($placeholders)
      ''',
      [cycle, ..._lockingStatuses],
    );
    return jsonOk({'locked': rows.map(rowToMap).toList()});
  });

  router.post('/api/audits/claim', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final processId = body['process_id'] as int?;
      if (processId == null || processId <= 0) {
        return jsonError('process_id is required', status: 400);
      }

      final db = serverDb.db;
      final cycle = (body['audit_cycle'] as String?)?.trim().isNotEmpty == true
          ? (body['audit_cycle'] as String).trim()
          : serverDb.getSetting('audit_cycle', ServerDatabase.defaultCycle);
      final auditorUsername = (body['auditor_username'] as String? ?? '').trim();
      final auditorName = (body['auditor_name'] as String? ?? '').trim();

      final result = serverDb.transaction(() {
        final placeholders = List.filled(_lockingStatuses.length, '?').join(', ');
        final existing = db.select(
          '''
          SELECT id, audit_number, auditor_name, auditor_username, status
          FROM audits
          WHERE process_id = ? AND audit_cycle = ? AND status IN ($placeholders)
          LIMIT 1
          ''',
          [processId, cycle, ..._lockingStatuses],
        );

        if (existing.isNotEmpty) {
          final row = existing.first;
          return (
            conflict: true,
            reopened: false,
            auditNumber: row['audit_number'] as String,
            holderName: row['auditor_name'] as String,
            status: row['status'] as String,
          );
        }

        // Reuse any reopened audit so previous data stays intact.
        final reopened = db.select(
          '''
          SELECT id, audit_number
          FROM audits
          WHERE process_id = ? AND audit_cycle = ? AND status = 'مفتوحة للتعديل'
          ORDER BY updated_at DESC
          LIMIT 1
          ''',
          [processId, cycle],
        );
        final nowIso = DateTime.now().toIso8601String();
        if (reopened.isNotEmpty) {
          final id = reopened.first['id'] as int;
          final auditNum = reopened.first['audit_number'] as String;
          db.execute(
            '''
            UPDATE audits
            SET auditor_id = ?, auditor_name = ?, auditor_username = ?,
                status = 'قائمة الأسئلة قيد التنفيذ', updated_at = ?
            WHERE id = ?
            ''',
            [
              body['auditor_id'] ?? 0,
              auditorName,
              auditorUsername,
              nowIso,
              id,
            ],
          );
          return (
            conflict: false,
            reopened: true,
            auditNumber: auditNum,
            holderName: auditorName,
            status: 'قائمة الأسئلة قيد التنفيذ',
          );
        }

        final countRow = db.select('SELECT COUNT(*) AS cnt FROM audits').first;
        final nextSeq = ((countRow['cnt'] as int?) ?? 0) + 1;
        final prefix = auditorUsername.isNotEmpty
            ? auditorUsername
                .toUpperCase()
                .substring(0, auditorUsername.length >= 2 ? 2 : 1)
            : 'IA';
        final year = DateTime.now().year;
        final auditNumber = '$prefix-$year-${nextSeq.toString().padLeft(3, '0')}';

        db.execute(
          '''
          INSERT INTO audits (
            audit_number, auditor_id, auditor_name, auditor_username,
            department_id, department_name, process_id, process_name,
            process_code, planned_date, actual_date, auditee_name,
            status, audit_cycle, created_at, updated_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, '', 'قائمة الأسئلة قيد التنفيذ', ?, ?, ?)
          ''',
          [
            auditNumber,
            body['auditor_id'] ?? 0,
            auditorName,
            auditorUsername,
            body['department_id'] ?? 0,
            body['department_name'] ?? '',
            processId,
            body['process_name'] ?? '',
            body['process_code'] ?? '',
            body['planned_date'] ?? '',
            body['planned_date'] ?? '',
            cycle,
            nowIso,
            nowIso,
          ],
        );

        return (
          conflict: false,
          reopened: false,
          auditNumber: auditNumber,
          holderName: auditorName,
          status: 'قائمة الأسئلة قيد التنفيذ',
        );
      });

      if (result.conflict) {
        return jsonOk({
          'error': 'process_locked',
          'audit_number': result.auditNumber,
          'auditor_name': result.holderName,
          'status': result.status,
        }, status: 409);
      }

      return jsonOk({
        'status': 'claimed',
        'audit_number': result.auditNumber,
        'reopened': result.reopened,
      }, status: 201);
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.post('/api/audits/toggle-status', (Request request) async {
    if (!AuthService.isManager(request)) {
      return jsonError('Manager role required', status: 403);
    }
    try {
      final body = await readJsonBody(request);
      final auditNumber = (body['audit_number'] as String? ?? '').trim();
      final action = (body['action'] as String? ?? '').trim();
      if (auditNumber.isEmpty || (action != 'reopen' && action != 'close')) {
        return jsonError('audit_number and action (reopen|close) required', status: 400);
      }
      final newStatus = action == 'reopen' ? 'مفتوحة للتعديل' : 'تمت الموافقة';
      final nowIso = DateTime.now().toIso8601String();
      final db = serverDb.db;
      final rows = db.select(
        'SELECT id FROM audits WHERE audit_number = ? LIMIT 1',
        [auditNumber],
      );
      if (rows.isEmpty) return jsonError('Audit not found', status: 404);
      db.execute(
        'UPDATE audits SET status = ?, updated_at = ? WHERE id = ?',
        [newStatus, nowIso, rows.first['id']],
      );
      return jsonOk({
        'status': 'ok',
        'audit_number': auditNumber,
        'new_status': newStatus,
      });
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.post('/api/audits/release', (Request request) async {
    if (!AuthService.isManager(request)) {
      return jsonError('Manager role required', status: 403);
    }
    try {
      final body = await readJsonBody(request);
      final auditNumber = (body['audit_number'] as String? ?? '').trim();
      if (auditNumber.isEmpty) {
        return jsonError('audit_number is required', status: 400);
      }
      final db = serverDb.db;
      final rows = db.select(
        'SELECT id, status FROM audits WHERE audit_number = ? LIMIT 1',
        [auditNumber],
      );
      if (rows.isEmpty) {
        return jsonError('Audit not found', status: 404);
      }
      final status = (rows.first['status'] as String?) ?? '';
      if (status == 'تمت الموافقة' || status == 'مكتملة') {
        return jsonError('Cannot release an already approved audit', status: 400);
      }
      db.execute('DELETE FROM audits WHERE id = ?', [rows.first['id']]);
      return jsonOk({'status': 'released', 'audit_number': auditNumber});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.get('/api/audits/by-number/<auditNumber>', (
    Request request,
    String auditNumber,
  ) {
    final decoded = Uri.decodeComponent(auditNumber);
    final db = serverDb.db;
    final auditRows = db.select(
      'SELECT * FROM audits WHERE audit_number = ? LIMIT 1',
      [decoded],
    );
    if (auditRows.isEmpty) {
      return jsonError('Audit not found', status: 404);
    }

    final audit = rowToMap(auditRows.first);
    final auditId = audit['id'] as int;
    final items = db
        .select(
          'SELECT * FROM question_items WHERE audit_id = ? ORDER BY item_number ASC',
          [auditId],
        )
        .map(rowToMap)
        .toList();
    final reportRows = db.select(
      'SELECT * FROM audit_reports WHERE audit_id = ? LIMIT 1',
      [auditId],
    );
    final cars = db
        .select(
          'SELECT * FROM corrective_actions WHERE audit_id = ? OR audit_number = ?',
          [auditId, decoded],
        )
        .map(rowToMap)
        .toList();
    final notes = db
        .select('SELECT * FROM review_notes WHERE audit_id = ?', [auditId])
        .map(rowToMap)
        .toList();

    return jsonOk({
      'audit': audit,
      'items': items,
      'report': reportRows.isNotEmpty ? rowToMap(reportRows.first) : null,
      'corrective_actions': cars,
      'review_notes': notes,
    });
  });

  router.post('/api/audits/sync', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final a = body['audit'] as Map<String, dynamic>?;
      if (a == null) {
        return jsonError('audit object is required', status: 400);
      }
      final auditNumber = (a['audit_number'] as String? ?? '').trim();
      if (auditNumber.isEmpty) {
        return jsonError('audit_number is required', status: 400);
      }

      final items = (body['items'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      final report = body['report'] as Map<String, dynamic>?;
      final notes = (body['review_notes'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();

      final db = serverDb.db;
      final serverAuditId = serverDb.transaction(() {
        final existing = db.select(
          'SELECT id FROM audits WHERE audit_number = ? LIMIT 1',
          [auditNumber],
        );

        late final int auditId;
        if (existing.isEmpty) {
          db.execute(
            '''
            INSERT INTO audits (
              audit_number, auditor_id, auditor_name, auditor_username,
              department_id, department_name, process_id, process_name,
              process_code, planned_date, actual_date, auditee_name,
              status, audit_cycle, form_code, form_date, form_retention,
              created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            [
              auditNumber,
              a['auditor_id'] ?? 0,
              a['auditor_name'] ?? '',
              a['auditor_username'] ?? '',
              a['department_id'] ?? 0,
              a['department_name'] ?? '',
              a['process_id'] ?? 0,
              a['process_name'] ?? '',
              a['process_code'] ?? '',
              a['planned_date'] ?? '',
              a['actual_date'] ?? '',
              a['auditee_name'] ?? '',
              a['status'] ?? '',
              a['audit_cycle'] ?? ServerDatabase.defaultCycle,
              a['form_code'] ?? 'QSE:04 / F:06',
              a['form_date'] ?? '15/08/2018',
              a['form_retention'] ?? '1 year',
              a['created_at'] ?? DateTime.now().toIso8601String(),
              a['updated_at'] ?? DateTime.now().toIso8601String(),
            ],
          );
          auditId = db.lastInsertRowId;
        } else {
          auditId = existing.first['id'] as int;
          db.execute(
            '''
            UPDATE audits SET
              auditor_id = ?, auditor_name = ?, auditor_username = ?,
              department_id = ?, department_name = ?, process_id = ?,
              process_name = ?, process_code = ?, planned_date = ?,
              actual_date = ?, auditee_name = ?, status = ?, audit_cycle = ?,
              form_code = ?, form_date = ?, form_retention = ?, updated_at = ?
            WHERE id = ?
            ''',
            [
              a['auditor_id'] ?? 0,
              a['auditor_name'] ?? '',
              a['auditor_username'] ?? '',
              a['department_id'] ?? 0,
              a['department_name'] ?? '',
              a['process_id'] ?? 0,
              a['process_name'] ?? '',
              a['process_code'] ?? '',
              a['planned_date'] ?? '',
              a['actual_date'] ?? '',
              a['auditee_name'] ?? '',
              a['status'] ?? '',
              a['audit_cycle'] ?? ServerDatabase.defaultCycle,
              a['form_code'] ?? 'QSE:04 / F:06',
              a['form_date'] ?? '15/08/2018',
              a['form_retention'] ?? '1 year',
              a['updated_at'] ?? DateTime.now().toIso8601String(),
              auditId,
            ],
          );
        }

        db.execute('DELETE FROM question_items WHERE audit_id = ?', [auditId]);
        final itemStmt = db.prepare(
          'INSERT INTO question_items (audit_id, item_number, requirement, is_compliant, physical_evidence) VALUES (?, ?, ?, ?, ?)',
        );
        for (final item in items) {
          itemStmt.execute([
            auditId,
            item['item_number'] ?? 0,
            item['requirement'] ?? '',
            item['is_compliant'],
            item['physical_evidence'] ?? '',
          ]);
        }
        itemStmt.dispose();

        if (report != null) {
          db.execute(
            '''
            INSERT OR REPLACE INTO audit_reports (
              audit_id, form_code, form_date, form_retention, audit_number,
              audit_date, process_name, department_name, audit_team,
              opening_attendees, closing_attendees, process_owner,
              process_owner_title, non_conformities_count, summary,
              positive_notes, strengths, improvement_opportunities, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            [
              auditId,
              report['form_code'] ?? 'QSE:04 / F:10',
              report['form_date'] ?? '15/08/2018',
              report['form_retention'] ?? '2 Years',
              report['audit_number'] ?? auditNumber,
              report['audit_date'] ?? '',
              report['process_name'] ?? '',
              report['department_name'] ?? '',
              report['audit_team'] ?? '',
              report['opening_attendees'] ?? '',
              report['closing_attendees'] ?? '',
              report['process_owner'] ?? '',
              report['process_owner_title'] ?? '',
              report['non_conformities_count'] ?? 0,
              report['summary'] ?? '',
              report['positive_notes'] ?? '',
              report['strengths'] ?? '',
              report['improvement_opportunities'] ?? '',
              report['updated_at'] ?? DateTime.now().toIso8601String(),
            ],
          );
        }

        db.execute('DELETE FROM review_notes WHERE audit_id = ?', [auditId]);
        final noteStmt = db.prepare(
          '''
          INSERT OR REPLACE INTO review_notes (
            audit_id, audit_number, page_type, field_key,
            field_label, note, author_name, created_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
        );
        for (final n in notes) {
          noteStmt.execute([
            auditId,
            n['audit_number'] ?? auditNumber,
            n['page_type'] ?? '',
            n['field_key'] ?? '',
            n['field_label'] ?? '',
            n['note'] ?? '',
            n['author_name'] ?? '',
            n['created_at'] ?? DateTime.now().toIso8601String(),
          ]);
        }
        noteStmt.dispose();

        return auditId;
      });

      return jsonOk({'status': 'ok', 'audit_id': serverAuditId});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.get('/api/non-conformities', (Request request) {
    final db = serverDb.db;
    final rows = db.select('''
      SELECT
        a.id AS audit_id,
        a.audit_number,
        a.department_name,
        a.process_name,
        a.process_code,
        a.auditor_name,
        a.planned_date,
        q.item_number,
        q.requirement,
        q.physical_evidence
      FROM question_items q
      INNER JOIN audits a ON a.id = q.audit_id
      WHERE q.is_compliant = 0
      ORDER BY a.department_name ASC, a.process_name ASC, q.item_number ASC
    ''');
    return jsonOk({'items': rows.map(rowToMap).toList()});
  });

  return router;
}
