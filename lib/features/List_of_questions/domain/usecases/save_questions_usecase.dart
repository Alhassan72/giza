import '../../../../shared/entities/audit_entity.dart';
import '../../../../shared/entities/question_item_entity.dart';
import '../repositories/questions_repository.dart';

class SaveQuestionsUseCase {
  final QuestionsRepository repository;

  const SaveQuestionsUseCase(this.repository);

  Future<AuditWithQuestions> call({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  }) {
    return repository.saveAuditAndQuestions(audit: audit, items: items);
  }
}
