import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../shared/constants/audit_status.dart';
import '../../shared/models/audit_model.dart';
import '../../shared/models/corrective_action_model.dart';
import '../database/app_database.dart';
import '../utils/evidence_helper.dart';
import 'api_client.dart';
import 'server_config_sync.dart';
import 'server_sync_models.dart';

class ServerAuditSync {
  final AppDatabase database;
  final ServerConfigSync configSync;
  final Map<int, String> _claimedAuditNumbers = {};
  final Map<String, String> _claimedCarNumbers = {};

  ServerAuditSync(this.database, this.configSync);

  String? consumeClaimedAuditNumber(int processId) =>
      _claimedAuditNumbers.remove(processId);

  String? consumeClaimedCarNumber(String auditNumber) =>
      _claimedCarNumbers.remove(auditNumber);

  static final RegExp _yearRegex = RegExp(r'\b(19|20)\d{2}\b');

  /// Extracts a 4-digit year from a date string (e.g. `15/08/2026` or `2026/08/15`).
  static String extractYear(String? dateStr, {String? fallbackDate}) {
    for (final candidate in [dateStr, fallbackDate]) {
      if (candidate == null || candidate.trim().isEmpty) continue;
      final match = _yearRegex.firstMatch(candidate);
      if (match != null) return match.group(0)!;
    }
    return DateTime.now().year.toString();
  }

  Future<void> pushAuditToServer(int auditId) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final db = await database.database;
      final auditRows = await db.query(
        'audits',
        where: 'id = ?',
        whereArgs: [auditId],
        limit: 1,
      );
      if (auditRows.isEmpty) return;

      final audit = AuditModel.fromMap(auditRows.first);
      final rawItems = await db.query(
        'question_items',
        where: 'audit_id = ?',
        whereArgs: [auditId],
        orderBy: 'item_number ASC',
      );

      final folderPath =
          '${audit.departmentName}/${audit.processName}/${audit.auditNumber}/قائمة الأسئلة';
      final items = <Map<String, dynamic>>[];
      for (final row in rawItems) {
        final mutable = Map<String, dynamic>.from(row);
        final rawEv = (mutable['physical_evidence'] as String?) ?? '';
        final uploadedEv = await EvidenceHelper.uploadIfLocal(
          rawEv,
          serverUrl: serverUrl,
          folderPath: folderPath,
        );
        if (uploadedEv != rawEv) {
          mutable['physical_evidence'] = uploadedEv;
          await db.update(
            'question_items',
            {'physical_evidence': uploadedEv},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
        items.add(mutable);
      }

      final reportRows = await db.query(
        'audit_reports',
        where: 'audit_id = ?',
        whereArgs: [auditId],
        limit: 1,
      );
      final noteRows = await db.query(
        'review_notes',
        where: 'audit_id = ?',
        whereArgs: [auditId],
      );

      final res = await ApiClient.instance.postJson(
        serverUrl,
        '/api/audits/sync',
        {
          'audit': audit.toMap(),
          'items': items,
          'report': reportRows.isNotEmpty ? reportRows.first : null,
          'review_notes': noteRows,
        },
      );

      if (res != null) {
        await db.update(
          'audits',
          {'sync_status': 'synced'},
          where: 'id = ?',
          whereArgs: [auditId],
        );
      }
    } catch (_) {}
  }

  static const Set<String> _lockingStatuses = AuditStatus.lockingStatuses;

  /// Atomically reserves a process on the server before an auditor starts.
  /// Returns `claimed: false` if another auditor already claimed it.
  Future<
    ({bool claimed, bool reopened, String? holderName, String? auditNumber})
  >
  claimProcessForAudit({
    required int auditorId,
    required String auditorName,
    required String auditorUsername,
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  }) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final cycle = await configSync.getCurrentCycle();
      final res = await ApiClient.instance.postJsonWithStatus(
        serverUrl,
        '/api/audits/claim',
        {
          'auditor_id': auditorId,
          'auditor_name': auditorName,
          'auditor_username': auditorUsername,
          'department_id': departmentId,
          'department_name': departmentName,
          'process_id': processId,
          'process_name': processName,
          'process_code': processCode,
          'planned_date': plannedDate,
          'audit_cycle': cycle,
        },
      );
      if (res == null) {
        return (
          claimed: true,
          reopened: false,
          holderName: null,
          auditNumber: null,
        );
      }
      if (res.statusCode == 409) {
        return (
          claimed: false,
          reopened: false,
          holderName: res.body?['auditor_name'] as String?,
          auditNumber: res.body?['audit_number'] as String?,
        );
      }
      final auditNum = res.body?['audit_number'] as String?;
      final isReopened = res.body?['reopened'] == true;
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      if (ok && auditNum != null && auditNum.isNotEmpty) {
        _claimedAuditNumbers[processId] = auditNum;
      }
      return (
        claimed: ok,
        reopened: isReopened,
        holderName: null,
        auditNumber: auditNum,
      );
    } catch (_) {
      return (
        claimed: true,
        reopened: false,
        holderName: null,
        auditNumber: null,
      );
    }
  }

  /// Toggles an audit between `'مفتوحة للتعديل'` (`reopen`) and `'تمت الموافقة'` (`close`).
  Future<bool> toggleAuditStatus(
    String auditNumber, {
    required bool reopen,
  }) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final res = await ApiClient.instance.postJson(
        serverUrl,
        '/api/audits/toggle-status',
        {'audit_number': auditNumber, 'action': reopen ? 'reopen' : 'close'},
      );
      return res != null;
    } catch (_) {
      return false;
    }
  }

  /// Releases a claimed/unapproved audit lock so another auditor can take the process.
  Future<bool> releaseAuditLock(String auditNumber) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final res = await ApiClient.instance.postJson(
        serverUrl,
        '/api/audits/release',
        {'audit_number': auditNumber},
      );
      if (res == null) return false;
      final db = await database.database;
      await db.delete(
        'audits',
        where: 'audit_number = ?',
        whereArgs: [auditNumber],
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Atomically reserves a non-conformity item for a corrective action request
  /// so two managers cannot create duplicate requests for the same item.
  Future<({bool claimed, String? requestNumber, String? requesterName})>
  claimNonConformityForCar({
    required String auditNumber,
    required int itemNumber,
    required String requesterName,
    required String requesterUsername,
    required String description,
  }) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final ncKey = '${auditNumber}_$itemNumber';
      final res = await ApiClient.instance.postJsonWithStatus(
        serverUrl,
        '/api/corrective-actions/claim',
        {
          'nc_key': ncKey,
          'audit_number': auditNumber,
          'requester_name': requesterName,
          'requester_username': requesterUsername,
          'non_conformity_description': description,
        },
      );
      if (res == null) {
        return (claimed: true, requestNumber: null, requesterName: null);
      }
      if (res.statusCode == 409) {
        return (
          claimed: false,
          requestNumber: res.body?['request_number'] as String?,
          requesterName: res.body?['requester_name'] as String?,
        );
      }
      final reqNum = res.body?['request_number'] as String?;
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      if (ok && reqNum != null && reqNum.isNotEmpty && auditNumber.isNotEmpty) {
        _claimedCarNumbers[auditNumber] = reqNum;
      }
      return (claimed: ok, requestNumber: reqNum, requesterName: null);
    } catch (_) {
      return (claimed: true, requestNumber: null, requesterName: null);
    }
  }

  /// Locks processes whose audit status is pending approval (`تحت الانتظار`)
  /// or approved/closed (`تمت الموافقة` / `مكتملة`).
  Future<Map<int, LockedProcessInfo>> getLockedProcessesForCurrentCycle({
    String? targetYear,
  }) async {
    final locked = <int, LockedProcessInfo>{};

    final db = await database.database;
    for (final row in await db.query('audits')) {
      final pid = row['process_id'] as int?;
      final status = (row['status'] as String?) ?? '';
      if (pid == null || pid <= 0) continue;
      if (_lockingStatuses.contains(status)) {
        _putLock(locked, row);
      }
    }

    try {
      final serverUrl = await configSync.getServerUrl();
      final data = await ApiClient.instance.getJson(
        serverUrl,
        '/api/audits/locked',
      );
      final list = (data?['locked'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      for (final item in list) {
        final pid = item['process_id'] as int?;
        if (pid != null && pid > 0) _putLock(locked, item);
      }
    } catch (_) {}

    return locked;
  }

  void _putLock(Map<int, LockedProcessInfo> map, Map<String, dynamic> a) {
    final pid = a['process_id'] as int;
    map[pid] = LockedProcessInfo(
      processId: pid,
      auditorName: (a['auditor_name'] as String?) ?? '',
      auditorUsername: (a['auditor_username'] as String?) ?? '',
      auditNumber: (a['audit_number'] as String?) ?? '',
      status: (a['status'] as String?) ?? '',
    );
  }

  ServerAuditSummary _summaryFromMap(Map<String, dynamic> a) {
    return ServerAuditSummary(
      auditNumber: a['audit_number'] as String,
      auditorName: a['auditor_name'] as String,
      auditorUsername: (a['auditor_username'] as String?) ?? '',
      departmentName: a['department_name'] as String,
      processName: a['process_name'] as String,
      processCode: a['process_code'] as String,
      plannedDate: a['planned_date'] as String,
      status: a['status'] as String,
      auditCycle:
          (a['audit_cycle'] as String?) ?? ServerConfigSync.defaultCycle,
      updatedAt: a['updated_at'] as String,
      questionsCount: (a['questions_count'] as int?) ?? 0,
      hasReport: a['has_report'] == true || a['has_report'] == 1,
      nonConformitiesCount: (a['non_conformities_count'] as int?) ?? 0,
    );
  }

  Future<List<ServerAuditSummary>> loadAllAuditsForManager() async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final data = await ApiClient.instance.getJson(serverUrl, '/api/audits');
      if (data != null) {
        final rows = (data['audits'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        return rows.map(_summaryFromMap).toList();
      }
    } catch (_) {}

    // Fallback to in-memory DB when server response is unavailable.
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT
        a.*,
        (SELECT COUNT(*) FROM question_items q WHERE q.audit_id = a.id) AS questions_count,
        (SELECT COUNT(*) FROM question_items q WHERE q.audit_id = a.id AND q.is_compliant = 0) AS non_conformities_count,
        EXISTS(SELECT 1 FROM audit_reports r WHERE r.audit_id = a.id) AS has_report
      FROM audits a
      ORDER BY a.updated_at DESC
    ''');
    return rows.map(_summaryFromMap).toList();
  }

  Future<void> pushCorrectiveActionToServer(CorrectiveActionModel car) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final db = await database.database;

      var auditNumber = car.sourceInternalAuditNo.trim();
      if (auditNumber.isEmpty && car.auditId != null) {
        final rows = await db.query(
          'audits',
          columns: ['audit_number'],
          where: 'id = ?',
          whereArgs: [car.auditId],
          limit: 1,
        );
        if (rows.isNotEmpty) {
          auditNumber = (rows.first['audit_number'] as String?) ?? '';
        }
      }

      final payload = Map<String, dynamic>.from(car.toMap());
      payload['audit_number'] = auditNumber;
      var folderPath = 'إجراءات تصحيحية عامة/${car.requestNumber}';
      if (auditNumber.isNotEmpty) {
        final aRows = await db.query(
          'audits',
          columns: ['department_name', 'process_name'],
          where: 'audit_number = ?',
          whereArgs: [auditNumber],
          limit: 1,
        );
        if (aRows.isNotEmpty) {
          final dept = (aRows.first['department_name'] as String?) ?? '';
          final proc = (aRows.first['process_name'] as String?) ?? '';
          if (dept.isNotEmpty && proc.isNotEmpty) {
            folderPath =
                '$dept/$proc/$auditNumber/الإجراءات التصحيحية/${car.requestNumber}';
          }
        }
      }
      final uploadedEv = await EvidenceHelper.uploadIfLocal(
        car.verificationEvidence,
        serverUrl: serverUrl,
        folderPath: folderPath,
      );
      if (uploadedEv != car.verificationEvidence) {
        payload['verification_evidence'] = uploadedEv;
        if (car.id != null) {
          await db.update(
            'corrective_actions',
            {'verification_evidence': uploadedEv},
            where: 'id = ?',
            whereArgs: [car.id],
          );
        }
      }

      await ApiClient.instance.postJson(
        serverUrl,
        '/api/corrective-actions',
        payload,
      );
    } catch (_) {}
  }

  Future<List<CorrectiveActionModel>> loadAllCorrectiveActionsFromServer({
    String? requesterUsername,
  }) async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final query =
          (requesterUsername != null && requesterUsername.trim().isNotEmpty)
          ? '?requester_username=${Uri.encodeQueryComponent(requesterUsername.trim())}'
          : '';
      final data = await ApiClient.instance.getJson(
        serverUrl,
        '/api/corrective-actions$query',
      );
      if (data == null) return const [];
      final rows = (data['corrective_actions'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      return rows.map(CorrectiveActionModel.fromMap).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<String> getNextCorrectiveActionNumber() async {
    try {
      final serverUrl = await configSync.getServerUrl();
      final data = await ApiClient.instance.getJson(
        serverUrl,
        '/api/corrective-actions/next-number',
      );
      final reqNum = data?['request_number'] as String?;
      if (reqNum != null && reqNum.isNotEmpty) return reqNum;
    } catch (_) {}

    final db = await database.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(MAX(CAST(request_number AS INTEGER)), 0) AS max_num FROM corrective_actions',
    );
    final maxNum = (rows.first['max_num'] as int?) ?? 0;
    return '${(maxNum < 0 ? 0 : maxNum) + 1}';
  }

  Future<List<AuditModel>> loadAllSavedAuditsMerged() async {
    final db = await database.database;
    final localRows = await db.query('audits', orderBy: 'id DESC');
    final byNum = <String, AuditModel>{
      for (final r in localRows)
        (r['audit_number'] as String): AuditModel.fromMap(r),
    };

    try {
      final serverUrl = await configSync.getServerUrl();
      final data = await ApiClient.instance.getJson(serverUrl, '/api/audits');
      final rows = (data?['audits'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      for (final a in rows) {
        final num = a['audit_number'] as String;
        if (!byNum.containsKey(num)) {
          byNum[num] = AuditModel.fromMap({...a, 'id': null});
        }
      }
    } catch (_) {}

    return byNum.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<int?> ensureAuditInLocalDbByNumber(String auditNumber) async {
    final db = await database.database;
    final existing = await db.query(
      'audits',
      columns: ['id', 'updated_at'],
      where: 'audit_number = ?',
      whereArgs: [auditNumber],
      limit: 1,
    );
    final localId = existing.isNotEmpty ? existing.first['id'] as int : null;
    final localUpdatedAt = existing.isNotEmpty
        ? (existing.first['updated_at'] as String?) ?? ''
        : '';

    try {
      final serverUrl = await configSync.getServerUrl();
      final encoded = Uri.encodeComponent(auditNumber);
      final data = await ApiClient.instance.getJson(
        serverUrl,
        '/api/audits/by-number/$encoded',
      );
      final a = data?['audit'] as Map<String, dynamic>?;
      if (a == null) return localId;

      final serverUpdatedAt = (a['updated_at'] as String?) ?? '';
      if (localId != null && serverUpdatedAt.compareTo(localUpdatedAt) < 0) {
        return localId;
      }

      return await db.transaction((txn) async {
        late final int targetId;
        final auditMap = Map<String, dynamic>.from(a)
          ..remove('id')
          ..['sync_status'] = 'synced';
        if (localId != null) {
          targetId = localId;
          await txn.update(
            'audits',
            auditMap,
            where: 'id = ?',
            whereArgs: [targetId],
          );
          await txn.delete(
            'question_items',
            where: 'audit_id = ?',
            whereArgs: [targetId],
          );
          await txn.delete(
            'audit_reports',
            where: 'audit_id = ?',
            whereArgs: [targetId],
          );
          await txn.delete(
            'review_notes',
            where: 'audit_id = ?',
            whereArgs: [targetId],
          );
        } else {
          targetId = await txn.insert('audits', auditMap);
        }

        final items = (data!['items'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        for (final item in items) {
          await txn.insert(
            'question_items',
            Map<String, dynamic>.from(item)
              ..remove('id')
              ..['audit_id'] = targetId,
          );
        }

        final report = data['report'] as Map<String, dynamic>?;
        if (report != null) {
          await txn.insert(
            'audit_reports',
            Map<String, dynamic>.from(report)
              ..remove('id')
              ..['audit_id'] = targetId,
          );
        }

        final cars = (data['corrective_actions'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        for (final car in cars) {
          await txn.insert(
            'corrective_actions',
            Map<String, dynamic>.from(car)
              ..remove('id')
              ..remove('audit_number')
              ..remove('nc_key')
              ..['audit_id'] = targetId,
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }

        final notes = (data['review_notes'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
        for (final n in notes) {
          await txn.insert(
            'review_notes',
            Map<String, dynamic>.from(n)
              ..remove('id')
              ..['audit_id'] = targetId,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        return targetId;
      });
    } catch (_) {
      return localId;
    }
  }

  /// Loads all non-compliant question items (`is_compliant == 0`) across
  /// local SQLite and synced server audits.
  Future<List<NonConformityItemSummary>> loadAllNonConformityItems() async {
    final byKey = <String, NonConformityItemSummary>{};
    final db = await database.database;

    final localRows = await db.rawQuery('''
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

    for (final r in localRows) {
      final auditNum = (r['audit_number'] as String?) ?? '';
      final itemNum = (r['item_number'] as int?) ?? 0;
      byKey['${auditNum}_$itemNum'] = NonConformityItemSummary(
        auditId: r['audit_id'] as int?,
        auditNumber: auditNum,
        departmentName: (r['department_name'] as String?) ?? '',
        processName: (r['process_name'] as String?) ?? '',
        processCode: (r['process_code'] as String?) ?? '',
        auditorName: (r['auditor_name'] as String?) ?? '',
        plannedDate: (r['planned_date'] as String?) ?? '',
        itemNumber: itemNum,
        requirement: (r['requirement'] as String?) ?? '',
        physicalEvidence: (r['physical_evidence'] as String?) ?? '',
      );
    }

    try {
      final serverUrl = await configSync.getServerUrl();
      final data = await ApiClient.instance.getJson(
        serverUrl,
        '/api/non-conformities',
      );
      final items = (data?['items'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      for (final item in items) {
        final auditNum = (item['audit_number'] as String?) ?? '';
        final itemNum = (item['item_number'] as int?) ?? 0;
        byKey.putIfAbsent(
          '${auditNum}_$itemNum',
          () => NonConformityItemSummary(
            auditId: null,
            auditNumber: auditNum,
            departmentName: (item['department_name'] as String?) ?? '',
            processName: (item['process_name'] as String?) ?? '',
            processCode: (item['process_code'] as String?) ?? '',
            auditorName: (item['auditor_name'] as String?) ?? '',
            plannedDate: (item['planned_date'] as String?) ?? '',
            itemNumber: itemNum,
            requirement: (item['requirement'] as String?) ?? '',
            physicalEvidence: (item['physical_evidence'] as String?) ?? '',
          ),
        );
      }
    } catch (_) {}

    final handledKeys = await _loadHandledNonConformityKeys(db);
    byKey.removeWhere((key, _) => handledKeys.contains(key));
    return byKey.values.toList();
  }

  Future<Set<String>> _loadHandledNonConformityKeys(Database db) async {
    final handled = <String>{};
    final auditNumById = <int, String>{};
    final audits = await db.query('audits', columns: ['id', 'audit_number']);
    for (final row in audits) {
      final id = row['id'] as int?;
      final number = (row['audit_number'] as String?) ?? '';
      if (id != null && number.isNotEmpty) auditNumById[id] = number;
    }

    final cars = <CorrectiveActionModel>[];
    final localCarRows = await db.query('corrective_actions');
    cars.addAll(localCarRows.map(CorrectiveActionModel.fromMap));
    cars.addAll(await loadAllCorrectiveActionsFromServer());

    final itemRegex = RegExp(r'رقم\s*البند\s*\(\s*(\d+)\s*\)');
    for (final car in cars) {
      if (car.updatedAt.compareTo(car.createdAt) <= 0) continue;

      var auditNumber = car.sourceInternalAuditNo.trim();
      if (auditNumber.isEmpty && car.auditId != null) {
        auditNumber = auditNumById[car.auditId] ?? '';
      }
      if (auditNumber.isEmpty) continue;

      final match = itemRegex.firstMatch(car.nonConformityDescription);
      if (match == null) continue;
      final itemNumber = int.tryParse(match.group(1) ?? '');
      if (itemNumber != null) handled.add('${auditNumber}_$itemNumber');
    }
    return handled;
  }
}
