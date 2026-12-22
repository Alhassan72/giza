import '../../../../shared/entities/corrective_action_entity.dart';
import '../../domain/repositories/corrective_action_repository.dart';
import '../data_sources/corrective_action_local_data_source.dart';

class CorrectiveActionRepositoryImpl implements CorrectiveActionRepository {
  final CorrectiveActionLocalDataSource localDataSource;

  const CorrectiveActionRepositoryImpl(this.localDataSource);

  @override
  Future<List<CorrectiveActionEntity>> getAllRequests({
    String? requesterUsername,
    bool isManager = false,
  }) {
    return localDataSource.getAllRequests(
      requesterUsername: requesterUsername,
      isManager: isManager,
    );
  }

  @override
  Future<CorrectiveActionEntity> createDraft({
    int? auditId,
    String? auditNumber,
    String? requesterName,
    String? requesterUsername,
    String? initialDescription,
  }) {
    return localDataSource.createDraft(
      auditId: auditId,
      auditNumber: auditNumber,
      requesterName: requesterName,
      requesterUsername: requesterUsername,
      initialDescription: initialDescription,
    );
  }

  @override
  Future<CorrectiveActionEntity> saveRequest(CorrectiveActionEntity entity) {
    return localDataSource.saveRequest(entity);
  }
}
