import '../../../../shared/entities/audit_entity.dart';
import '../repositories/questions_repository.dart';

class GetUserAuditsUseCase {
  final QuestionsRepository repository;

  const GetUserAuditsUseCase(this.repository);

  Future<List<AuditEntity>> call(int auditorId) {
    return repository.getUserAudits(auditorId);
  }
}
