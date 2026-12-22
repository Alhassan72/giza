import '../entities/audit_entity.dart';

class AuditModel extends AuditEntity {
  const AuditModel({
    super.id,
    required super.auditNumber,
    required super.auditorId,
    required super.auditorName,
    super.auditorUsername,
    required super.departmentId,
    required super.departmentName,
    required super.processId,
    required super.processName,
    required super.processCode,
    required super.plannedDate,
    required super.actualDate,
    required super.auditeeName,
    required super.status,
    super.auditCycle,
    super.syncStatus,
    super.formCode,
    super.formDate,
    super.formRetention,
    required super.createdAt,
    required super.updatedAt,
  });

  factory AuditModel.fromEntity(AuditEntity entity) {
    return AuditModel(
      id: entity.id,
      auditNumber: entity.auditNumber,
      auditorId: entity.auditorId,
      auditorName: entity.auditorName,
      auditorUsername: entity.auditorUsername,
      departmentId: entity.departmentId,
      departmentName: entity.departmentName,
      processId: entity.processId,
      processName: entity.processName,
      processCode: entity.processCode,
      plannedDate: entity.plannedDate,
      actualDate: entity.actualDate,
      auditeeName: entity.auditeeName,
      status: entity.status,
      auditCycle: entity.auditCycle,
      syncStatus: entity.syncStatus,
      formCode: entity.formCode,
      formDate: entity.formDate,
      formRetention: entity.formRetention,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory AuditModel.fromMap(Map<String, dynamic> map) {
    return AuditModel(
      id: map['id'] as int?,
      auditNumber: map['audit_number'] as String,
      auditorId: map['auditor_id'] as int,
      auditorName: map['auditor_name'] as String,
      auditorUsername: (map['auditor_username'] as String?) ?? '',
      departmentId: map['department_id'] as int,
      departmentName: map['department_name'] as String,
      processId: map['process_id'] as int,
      processName: map['process_name'] as String,
      processCode: map['process_code'] as String,
      plannedDate: map['planned_date'] as String,
      actualDate: map['actual_date'] as String,
      auditeeName: map['auditee_name'] as String,
      status: map['status'] as String,
      auditCycle: (map['audit_cycle'] as String?) ?? '2026-H1',
      syncStatus: (map['sync_status'] as String?) ?? 'pending',
      formCode: (map['form_code'] as String?) ?? 'QSE:04 / F:06',
      formDate: (map['form_date'] as String?) ?? '15/08/2018',
      formRetention: (map['form_retention'] as String?) ?? '1 year',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'audit_number': auditNumber,
      'auditor_id': auditorId,
      'auditor_name': auditorName,
      'auditor_username': auditorUsername,
      'department_id': departmentId,
      'department_name': departmentName,
      'process_id': processId,
      'process_name': processName,
      'process_code': processCode,
      'planned_date': plannedDate,
      'actual_date': actualDate,
      'auditee_name': auditeeName,
      'status': status,
      'audit_cycle': auditCycle,
      'sync_status': syncStatus,
      'form_code': formCode,
      'form_date': formDate,
      'form_retention': formRetention,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
