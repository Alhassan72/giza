import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/audit_report_entity.dart';
import '../../domain/repositories/audit_report_repository.dart';
import '../data_sources/audit_report_local_data_source.dart';

class AuditReportRepositoryImpl implements AuditReportRepository {
  final AuditReportLocalDataSource localDataSource;

  const AuditReportRepositoryImpl(this.localDataSource);

  @override
  Future<AuditReportEntity> loadOrInitReport({
    required AuditEntity audit,
    required int nonConformitiesCount,
  }) {
    return localDataSource.loadOrInitReport(
      audit: audit,
      nonConformitiesCount: nonConformitiesCount,
    );
  }

  @override
  Future<AuditReportEntity> saveReport({
    required AuditReportEntity report,
    bool completeAudit = false,
  }) {
    return localDataSource.saveReport(
      report: report,
      completeAudit: completeAudit,
    );
  }
}
