import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/audit_report_entity.dart';

abstract class AuditReportRepository {
  Future<AuditReportEntity> loadOrInitReport({
    required AuditEntity audit,
    required int nonConformitiesCount,
  });

  Future<AuditReportEntity> saveReport({
    required AuditReportEntity report,
    bool completeAudit = false,
  });
}
