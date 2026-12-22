import '../../../../shared/entities/corrective_action_entity.dart';
import '../repositories/corrective_action_repository.dart';

class SaveCorrectiveActionUseCase {
  final CorrectiveActionRepository repository;

  const SaveCorrectiveActionUseCase(this.repository);

  Future<CorrectiveActionEntity> call(CorrectiveActionEntity entity) {
    return repository.saveRequest(entity);
  }
}
