import '../../../../shared/entities/audit_report_entity.dart';
import '../repositories/audit_report_repository.dart';

class SaveAuditReportUseCase {
  final AuditReportRepository repository;

  const SaveAuditReportUseCase(this.repository);

  Future<AuditReportEntity> call({
    required AuditReportEntity report,
    bool completeAudit = false,
  }) {
    return repository.saveReport(report: report, completeAudit: completeAudit);
  }
}
