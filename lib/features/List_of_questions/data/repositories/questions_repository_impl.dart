import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/question_item_entity.dart';
import '../../domain/repositories/questions_repository.dart';
import '../data_sources/questions_local_data_source.dart';

class QuestionsRepositoryImpl implements QuestionsRepository {
  final QuestionsLocalDataSource localDataSource;

  const QuestionsRepositoryImpl(this.localDataSource);

  @override
  Future<AuditWithQuestions> createAudit({
    required int auditorId,
    required String auditorName,
    String auditorUsername = '',
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  }) {
    return localDataSource.createAudit(
      auditorId: auditorId,
      auditorName: auditorName,
      auditorUsername: auditorUsername,
      departmentId: departmentId,
      departmentName: departmentName,
      processId: processId,
      processName: processName,
      processCode: processCode,
      plannedDate: plannedDate,
    );
  }

  @override
  Future<AuditWithQuestions> loadAuditById(int auditId) {
    return localDataSource.loadAuditById(auditId);
  }

  @override
  Future<AuditWithQuestions> saveAuditAndQuestions({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  }) {
    return localDataSource.saveAuditAndQuestions(audit: audit, items: items);
  }

  @override
  Future<List<AuditEntity>> getUserAudits(int auditorId) {
    return localDataSource.getUserAudits(auditorId);
  }
}
