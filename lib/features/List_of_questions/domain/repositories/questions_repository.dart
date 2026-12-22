import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/question_item_entity.dart';

class AuditWithQuestions {
  final AuditEntity audit;
  final List<QuestionItemEntity> items;

  const AuditWithQuestions({required this.audit, required this.items});
}

abstract class QuestionsRepository {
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
  });

  Future<AuditWithQuestions> loadAuditById(int auditId);

  Future<AuditWithQuestions> saveAuditAndQuestions({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  });

  Future<List<AuditEntity>> getUserAudits(int auditorId);
}
