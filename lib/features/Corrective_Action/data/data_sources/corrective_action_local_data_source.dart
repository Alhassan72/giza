import 'dart:async';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../../../shared/entities/corrective_action_entity.dart';
import '../../../../shared/models/corrective_action_model.dart';

abstract class CorrectiveActionLocalDataSource {
  Future<List<CorrectiveActionModel>> getAllRequests({
    String? requesterUsername,
    bool isManager = false,
  });

  Future<CorrectiveActionModel> createDraft({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  });

  Future<CorrectiveActionModel> saveRequest(CorrectiveActionEntity entity);
}

class CorrectiveActionLocalDataSourceImpl
    implements CorrectiveActionLocalDataSource {
  final AppDatabase database;
  final ServerSyncService? syncService;

  const CorrectiveActionLocalDataSourceImpl(this.database, [this.syncService]);

  @override
  Future<List<CorrectiveActionModel>> getAllRequests({
    String? requesterUsername,
    bool isManager = false,
  }) async {
    final db = await database.database;

    // Pull latest corrective actions from server and merge into local DB.
    final serverList =
        await syncService?.loadAllCorrectiveActionsFromServer(
          requesterUsername: isManager ? null : requesterUsername,
        ) ??
        const [];
    await _mergeServerCarsIntoLocal(db, serverList);

    final rows = (!isManager &&
            requesterUsername != null &&
            requesterUsername.isNotEmpty)
        ? await db.query(
            'corrective_actions',
            where: 'requester_username = ?',
            whereArgs: [requesterUsername],
            orderBy: 'request_number DESC',
          )
        : await db.query(
            'corrective_actions',
            orderBy: 'request_number DESC',
          );
    return rows.map(CorrectiveActionModel.fromMap).toList();
  }

  Future<void> _mergeServerCarsIntoLocal(
    Database db,
    List<CorrectiveActionModel> serverList,
  ) async {
    if (serverList.isEmpty) return;

    final localRows = await db.query('corrective_actions');
    final localByNum = <String, CorrectiveActionModel>{
      for (final r in localRows)
        (r['request_number'] as String): CorrectiveActionModel.fromMap(r),
    };

    final auditRows = await db.query('audits', columns: ['id', 'audit_number']);
    final auditIdByNum = <String, int>{
      for (final a in auditRows)
        if ((a['audit_number'] as String?)?.isNotEmpty == true)
          (a['audit_number'] as String): (a['id'] as int),
    };

    for (final s in serverList) {
      final existing = localByNum[s.requestNumber];
      if (existing != null &&
          s.updatedAt.compareTo(existing.updatedAt) <= 0) {
        continue;
      }
      final resolvedAuditId = auditIdByNum[s.sourceInternalAuditNo];
      final map = Map<String, dynamic>.from(s.toMap())
        ..remove('id')
        ..['audit_id'] = resolvedAuditId ?? existing?.auditId;

      if (existing == null) {
        await db.insert('corrective_actions', map);
      } else {
        await db.update(
          'corrective_actions',
          map,
          where: 'id = ?',
          whereArgs: [existing.id],
        );
      }
    }
  }

  @override
  Future<CorrectiveActionModel> createDraft({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  }) async {
    final db = await database.database;
    final reqNumber =
        (auditNumber != null && auditNumber.isNotEmpty
            ? syncService?.consumeClaimedCarNumber(auditNumber)
            : null) ??
        await syncService?.getNextCorrectiveActionNumber() ??
        '${(((await db.rawQuery('SELECT COUNT(*) AS cnt FROM corrective_actions')).first['cnt'] as int?) ?? 0) + 1}';

    final now = DateTime.now();
    final today =
        '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
    final nowIso = now.toIso8601String();

    final draft = CorrectiveActionModel(
      auditId: auditId,
      requestNumber: reqNumber,
      requestDate: today,
      sourceInternalAudit: auditId != null,
      sourceInternalAuditNo: auditNumber ?? '',
      nonConformityDescription: initialDescription ?? '',
      requesterName: requesterName ?? '',
      requesterUsername: requesterUsername ?? '',
      createdAt: nowIso,
      updatedAt: nowIso,
    );

    final id = await db.insert('corrective_actions', draft.toMap());
    final saved = CorrectiveActionModel.fromEntity(draft.copyWith(id: id));
    if (syncService != null) {
      unawaited(syncService!.pushCorrectiveActionToServer(saved));
    }
    return saved;
  }

  @override
  Future<CorrectiveActionModel> saveRequest(
    CorrectiveActionEntity entity,
  ) async {
    final db = await database.database;
    final nowIso = DateTime.now().toIso8601String();
    final model = CorrectiveActionModel.fromEntity(
      entity.copyWith(updatedAt: nowIso),
    );

    if (model.id == null) {
      final id = await db.insert('corrective_actions', model.toMap());
      final saved = CorrectiveActionModel.fromEntity(model.copyWith(id: id));
      if (syncService != null) {
        unawaited(syncService!.pushCorrectiveActionToServer(saved));
        if (saved.auditId != null) {
          unawaited(syncService!.pushAuditToServer(saved.auditId!));
        }
      }
      return saved;
    }

    await db.update(
      'corrective_actions',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
    if (syncService != null) {
      unawaited(syncService!.pushCorrectiveActionToServer(model));
      if (model.auditId != null) {
        unawaited(syncService!.pushAuditToServer(model.auditId!));
      }
    }
    return model;
  }
}
