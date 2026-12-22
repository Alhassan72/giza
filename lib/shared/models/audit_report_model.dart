import '../entities/audit_report_entity.dart';

class AuditReportModel extends AuditReportEntity {
  const AuditReportModel({
    super.id,
    required super.auditId,
    super.formCode,
    super.formDate,
    super.formRetention,
    super.auditNumber,
    super.auditDate,
    required super.processName,
    required super.departmentName,
    required super.auditTeam,
    required super.openingAttendees,
    required super.closingAttendees,
    required super.processOwner,
    required super.processOwnerTitle,
    required super.nonConformitiesCount,
    required super.summary,
    required super.positiveNotes,
    required super.strengths,
    required super.improvementOpportunities,
    required super.updatedAt,
  });

  factory AuditReportModel.fromEntity(AuditReportEntity entity) {
    return AuditReportModel(
      id: entity.id,
      auditId: entity.auditId,
      formCode: entity.formCode,
      formDate: entity.formDate,
      formRetention: entity.formRetention,
      auditNumber: entity.auditNumber,
      auditDate: entity.auditDate,
      processName: entity.processName,
      departmentName: entity.departmentName,
      auditTeam: entity.auditTeam,
      openingAttendees: entity.openingAttendees,
      closingAttendees: entity.closingAttendees,
      processOwner: entity.processOwner,
      processOwnerTitle: entity.processOwnerTitle,
      nonConformitiesCount: entity.nonConformitiesCount,
      summary: entity.summary,
      positiveNotes: entity.positiveNotes,
      strengths: entity.strengths,
      improvementOpportunities: entity.improvementOpportunities,
      updatedAt: entity.updatedAt,
    );
  }

  factory AuditReportModel.fromMap(Map<String, dynamic> map) {
    return AuditReportModel(
      id: map['id'] as int?,
      auditId: map['audit_id'] as int,
      formCode: (map['form_code'] as String?) ?? 'QSE:04 / F:10',
      formDate: (map['form_date'] as String?) ?? '15/08/2018',
      formRetention: (map['form_retention'] as String?) ?? '2 Years',
      auditNumber: (map['audit_number'] as String?) ?? '',
      auditDate: (map['audit_date'] as String?) ?? '',
      processName: map['process_name'] as String,
      departmentName: map['department_name'] as String,
      auditTeam: map['audit_team'] as String,
      openingAttendees: map['opening_attendees'] as String,
      closingAttendees: map['closing_attendees'] as String,
      processOwner: map['process_owner'] as String,
      processOwnerTitle: map['process_owner_title'] as String,
      nonConformitiesCount: map['non_conformities_count'] as int,
      summary: map['summary'] as String,
      positiveNotes: map['positive_notes'] as String,
      strengths: map['strengths'] as String,
      improvementOpportunities: map['improvement_opportunities'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'audit_id': auditId,
      'form_code': formCode,
      'form_date': formDate,
      'form_retention': formRetention,
      'audit_number': auditNumber,
      'audit_date': auditDate,
      'process_name': processName,
      'department_name': departmentName,
      'audit_team': auditTeam,
      'opening_attendees': openingAttendees,
      'closing_attendees': closingAttendees,
      'process_owner': processOwner,
      'process_owner_title': processOwnerTitle,
      'non_conformities_count': nonConformitiesCount,
      'summary': summary,
      'positive_notes': positiveNotes,
      'strengths': strengths,
      'improvement_opportunities': improvementOpportunities,
      'updated_at': updatedAt,
    };
  }
}
