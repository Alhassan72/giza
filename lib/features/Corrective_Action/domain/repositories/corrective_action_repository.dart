import '../../../../shared/entities/corrective_action_entity.dart';

abstract class CorrectiveActionRepository {
  Future<List<CorrectiveActionEntity>> getAllRequests({
    String? requesterUsername,
    bool isManager = false,
  });

  Future<CorrectiveActionEntity> createDraft({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  });

  Future<CorrectiveActionEntity> saveRequest(CorrectiveActionEntity entity);
}
