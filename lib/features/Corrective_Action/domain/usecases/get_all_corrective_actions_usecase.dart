import '../../../../shared/entities/corrective_action_entity.dart';
import '../repositories/corrective_action_repository.dart';

class GetAllCorrectiveActionsUseCase {
  final CorrectiveActionRepository repository;

  const GetAllCorrectiveActionsUseCase(this.repository);

  Future<List<CorrectiveActionEntity>> call({
    String? requesterUsername,
    bool isManager = false,
  }) => repository.getAllRequests(
    requesterUsername: requesterUsername,
    isManager: isManager,
  );
}
