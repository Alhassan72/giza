import 'dart:async';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/server_sync_service.dart';
import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/audit_report_entity.dart';
import '../../../../shared/models/audit_report_model.dart';

abstract class AuditReportLocalDataSource {
  Future<AuditReportModel> loadOrInitReport({
    required AuditEntity audit,
    required int nonConformitiesCount,
  });

  Future<AuditReportModel> saveReport({
    required AuditReportEntity report,
    bool completeAudit = false,
  });
}

class AuditReportLocalDataSourceImpl implements AuditReportLocalDataSource {
  final AppDatabase database;
  final ServerSyncService? syncService;

  const AuditReportLocalDataSourceImpl(this.database, [this.syncService]);

  @override
  Future<AuditReportModel> loadOrInitReport({
    required AuditEntity audit,
    required int nonConformitiesCount,
  }) async {
    final db = await database.database;
    final auditId = audit.id!;
    final rows = await db.query(
      'audit_reports',
      where: 'audit_id = ?',
      whereArgs: [auditId],
      limit: 1,
    );

    if (rows.isNotEmpty) {
      final existing = AuditReportModel.fromMap(rows.first);
      final defaultDate = audit.actualDate.isEmpty
          ? audit.plannedDate
          : audit.actualDate;
      return AuditReportModel.fromEntity(
        existing.copyWith(
          nonConformitiesCount: nonConformitiesCount,
          auditNumber: existing.auditNumber.isEmpty
              ? audit.auditNumber
              : existing.auditNumber,
          auditDate: existing.auditDate.isEmpty
              ? defaultDate
              : existing.auditDate,
        ),
      );
    }

    final nowIso = DateTime.now().toIso8601String();
    final defaultDate = audit.actualDate.isEmpty
        ? audit.plannedDate
        : audit.actualDate;
    final initial = AuditReportModel(
      auditId: auditId,
      auditNumber: audit.auditNumber,
      auditDate: defaultDate,
      processName: audit.processName,
      departmentName: audit.departmentName,
      auditTeam: audit.auditorName,
      openingAttendees: audit.auditeeName,
      closingAttendees: audit.auditeeName,
      processOwner: audit.auditeeName,
      processOwnerTitle: '',
      nonConformitiesCount: nonConformitiesCount,
      summary: '',
      positiveNotes: '',
      strengths: '',
      improvementOpportunities: '',
      updatedAt: nowIso,
    );

    final id = await db.insert('audit_reports', initial.toMap());
    return AuditReportModel.fromEntity(initial.copyWith(id: id));
  }

  @override
  Future<AuditReportModel> saveReport({
    required AuditReportEntity report,
    bool completeAudit = false,
  }) async {
    final db = await database.database;
    final nowIso = DateTime.now().toIso8601String();
    final model = AuditReportModel.fromEntity(
      report.copyWith(updatedAt: nowIso),
    );

    await db.transaction((txn) async {
      if (model.id == null) {
        await txn.insert('audit_reports', model.toMap());
      } else {
        await txn.update(
          'audit_reports',
          model.toMap(),
          where: 'id = ?',
          whereArgs: [model.id],
        );
      }

      await txn.update(
        'audits',
        {
          'status': completeAudit ? 'مكتملة' : 'تقرير المراجعة قيد التنفيذ',
          'sync_status': 'pending',
          'updated_at': nowIso,
        },
        where: 'id = ?',
        whereArgs: [model.auditId],
      );
    });

    if (syncService != null) {
      unawaited(syncService!.pushAuditToServer(model.auditId));
    }

    final rows = await db.query(
      'audit_reports',
      where: 'audit_id = ?',
      whereArgs: [model.auditId],
      limit: 1,
    );
    return AuditReportModel.fromMap(rows.first);
  }
}
