import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../db/server_database.dart';
import '../utils/json_response.dart';

Router carRoutes(ServerDatabase serverDb) {
  final router = Router();

  router.get('/api/corrective-actions', (Request request) {
    final requester = request.url.queryParameters['requester_username']?.trim();
    final db = serverDb.db;
    final rows = (requester != null && requester.isNotEmpty)
        ? db.select(
            'SELECT * FROM corrective_actions WHERE requester_username = ? ORDER BY request_number DESC',
            [requester],
          )
        : db.select(
            'SELECT * FROM corrective_actions ORDER BY request_number DESC',
          );
    return jsonOk({'corrective_actions': rows.map(rowToMap).toList()});
  });

  router.get('/api/corrective-actions/next-number', (Request request) {
    final db = serverDb.db;
    final rows = db.select(
      'SELECT COALESCE(MAX(CAST(request_number AS INTEGER)), 0) AS max_num FROM corrective_actions',
    );
    final maxNum = (rows.first['max_num'] as int?) ?? 0;
    final nextNum = (maxNum < 0 ? 0 : maxNum) + 1;
    return jsonOk({'request_number': '$nextNum'});
  });

  router.post('/api/corrective-actions/claim', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final ncKey = (body['nc_key'] as String? ?? '').trim();
      final auditNumber = (body['audit_number'] as String? ?? '').trim();
      if (ncKey.isEmpty) {
        return jsonError('nc_key is required', status: 400);
      }

      final db = serverDb.db;
      final result = serverDb.transaction(() {
        final existing = db.select(
          'SELECT request_number, requester_name FROM corrective_actions WHERE nc_key = ? LIMIT 1',
          [ncKey],
        );
        if (existing.isNotEmpty) {
          return (
            conflict: true,
            requestNumber: existing.first['request_number'] as String,
            requesterName: existing.first['requester_name'] as String,
          );
        }

        final maxRow = db
            .select(
              'SELECT COALESCE(MAX(CAST(request_number AS INTEGER)), 0) AS max_num FROM corrective_actions',
            )
            .first;
        final maxNum = (maxRow['max_num'] as int?) ?? 0;
        final nextNum = '${(maxNum < 0 ? 0 : maxNum) + 1}';

        int? resolvedAuditId;
        if (auditNumber.isNotEmpty) {
          final auditRows = db.select(
            'SELECT id FROM audits WHERE audit_number = ? LIMIT 1',
            [auditNumber],
          );
          if (auditRows.isNotEmpty) {
            resolvedAuditId = auditRows.first['id'] as int;
          }
        }

        final now = DateTime.now();
        final today =
            '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
        final nowIso = now.toIso8601String();
        final requesterName = (body['requester_name'] as String? ?? '').trim();

        db.execute(
          '''
          INSERT INTO corrective_actions (
            audit_id, audit_number, nc_key, request_number, request_date,
            source_internal_audit, source_internal_audit_no,
            non_conformity_description, requester_name, requester_username,
            created_at, updated_at
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            resolvedAuditId,
            auditNumber,
            ncKey,
            nextNum,
            today,
            auditNumber.isNotEmpty ? 1 : 0,
            auditNumber,
            body['non_conformity_description'] ?? '',
            requesterName,
            body['requester_username'] ?? '',
            nowIso,
            nowIso,
          ],
        );

        return (
          conflict: false,
          requestNumber: nextNum,
          requesterName: requesterName,
        );
      });

      if (result.conflict) {
        return jsonOk({
          'error': 'already_claimed',
          'request_number': result.requestNumber,
          'requester_name': result.requesterName,
        }, status: 409);
      }

      return jsonOk({
        'status': 'claimed',
        'request_number': result.requestNumber,
      }, status: 201);
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  router.post('/api/corrective-actions', (Request request) async {
    try {
      final body = await readJsonBody(request);
      final reqNumber = (body['request_number'] as String? ?? '').trim();
      if (reqNumber.isEmpty) {
        return jsonError('request_number is required', status: 400);
      }

      final db = serverDb.db;
      var auditNumber = (body['audit_number'] as String? ?? '').trim();
      if (auditNumber.isEmpty) {
        auditNumber =
            (body['source_internal_audit_no'] as String? ?? '').trim();
      }

      int? resolvedAuditId;
      if (auditNumber.isNotEmpty) {
        final auditRows = db.select(
          'SELECT id FROM audits WHERE audit_number = ? LIMIT 1',
          [auditNumber],
        );
        if (auditRows.isNotEmpty) {
          resolvedAuditId = auditRows.first['id'] as int;
        }
      }

      db.execute(
        '''
        INSERT INTO corrective_actions (
          audit_id, audit_number, form_code, form_date, form_retention,
          request_number, request_date,
          source_internal_audit, source_internal_audit_no,
          source_customer_complaints, source_customer_complaints_no,
          source_management_review, source_management_review_no,
          source_work_env, source_non_conforming, source_employee_notes,
          non_conformity_description, requester_name, requester_username,
          requester_signature, immediate_action, root_cause,
          corrective_action_taken, responsible_person, responsible_signature,
          expected_date, followup_date_1, followup_date_2, followup_status,
          completion_date, followup_person, verification_evidence,
          manager_opinion, closing_date, manager_signature, notes,
          created_at, updated_at
        ) VALUES (
          ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,
          ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
        )
        ON CONFLICT(request_number) DO UPDATE SET
          audit_id = excluded.audit_id,
          audit_number = excluded.audit_number,
          form_code = excluded.form_code,
          form_date = excluded.form_date,
          form_retention = excluded.form_retention,
          request_date = excluded.request_date,
          source_internal_audit = excluded.source_internal_audit,
          source_internal_audit_no = excluded.source_internal_audit_no,
          source_customer_complaints = excluded.source_customer_complaints,
          source_customer_complaints_no = excluded.source_customer_complaints_no,
          source_management_review = excluded.source_management_review,
          source_management_review_no = excluded.source_management_review_no,
          source_work_env = excluded.source_work_env,
          source_non_conforming = excluded.source_non_conforming,
          source_employee_notes = excluded.source_employee_notes,
          non_conformity_description = excluded.non_conformity_description,
          requester_name = excluded.requester_name,
          requester_username = excluded.requester_username,
          requester_signature = excluded.requester_signature,
          immediate_action = excluded.immediate_action,
          root_cause = excluded.root_cause,
          corrective_action_taken = excluded.corrective_action_taken,
          responsible_person = excluded.responsible_person,
          responsible_signature = excluded.responsible_signature,
          expected_date = excluded.expected_date,
          followup_date_1 = excluded.followup_date_1,
          followup_date_2 = excluded.followup_date_2,
          followup_status = excluded.followup_status,
          completion_date = excluded.completion_date,
          followup_person = excluded.followup_person,
          verification_evidence = excluded.verification_evidence,
          manager_opinion = excluded.manager_opinion,
          closing_date = excluded.closing_date,
          manager_signature = excluded.manager_signature,
          notes = excluded.notes,
          updated_at = excluded.updated_at
        ''',
        [
          resolvedAuditId,
          auditNumber,
          body['form_code'] ?? 'QSE:03 / F: 01',
          body['form_date'] ?? '15/08/2018',
          body['form_retention'] ?? '2 years',
          reqNumber,
          body['request_date'] ?? '',
          body['source_internal_audit'] ?? 0,
          body['source_internal_audit_no'] ?? '',
          body['source_customer_complaints'] ?? 0,
          body['source_customer_complaints_no'] ?? '',
          body['source_management_review'] ?? 0,
          body['source_management_review_no'] ?? '',
          body['source_work_env'] ?? 0,
          body['source_non_conforming'] ?? 0,
          body['source_employee_notes'] ?? 0,
          body['non_conformity_description'] ?? '',
          body['requester_name'] ?? '',
          body['requester_username'] ?? '',
          body['requester_signature'] ?? '',
          body['immediate_action'] ?? '',
          body['root_cause'] ?? '',
          body['corrective_action_taken'] ?? '',
          body['responsible_person'] ?? '',
          body['responsible_signature'] ?? '',
          body['expected_date'] ?? '',
          body['followup_date_1'] ?? '',
          body['followup_date_2'] ?? '',
          body['followup_status'] ?? '',
          body['completion_date'] ?? '',
          body['followup_person'] ?? '',
          body['verification_evidence'] ?? '',
          body['manager_opinion'] ?? '',
          body['closing_date'] ?? '',
          body['manager_signature'] ?? '',
          body['notes'] ?? '',
          body['created_at'] ?? DateTime.now().toIso8601String(),
          body['updated_at'] ?? DateTime.now().toIso8601String(),
        ],
      );

      return jsonOk({'status': 'ok', 'request_number': reqNumber});
    } on FormatException catch (e) {
      return jsonError(e.message, status: 400);
    }
  });

  return router;
}
