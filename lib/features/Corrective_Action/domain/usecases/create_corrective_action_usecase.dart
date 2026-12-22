import '../../../../shared/entities/corrective_action_entity.dart';
import '../repositories/corrective_action_repository.dart';

class CreateCorrectiveActionUseCase {
  final CorrectiveActionRepository repository;

  const CreateCorrectiveActionUseCase(this.repository);

  Future<CorrectiveActionEntity> call({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  }) {
    return repository.createDraft(
      auditId: auditId,
      auditNumber: auditNumber,
      requesterName: requesterName,
      requesterUsername: requesterUsername,
      initialDescription: initialDescription,
    );
  }
}
