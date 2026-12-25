import '../../shared/models/audit_model.dart';
import '../../shared/models/corrective_action_model.dart';
import '../database/app_database.dart';
import 'server_audit_sync.dart';
import 'server_config_sync.dart';
import 'server_sync_models.dart';

class ServerSyncService {
  final ServerConfigSync _configSync;
  final ServerAuditSync _auditSync;

  ServerSyncService(AppDatabase database)
    : _configSync = ServerConfigSync(database),
      _auditSync = ServerAuditSync(database, ServerConfigSync(database));

  Future<String> getServerUrl() => _configSync.getServerUrl();
  Future<void> setServerUrl(String url) => _configSync.setServerUrl(url);
  Future<String> getCurrentCycle() => _configSync.getCurrentCycle();
  Future<void> setCurrentCycle(String cycle) =>
      _configSync.setCurrentCycle(cycle);
  Future<bool> testConnection([String? customUrl]) =>
      _configSync.testConnection(customUrl);
  Future<void> pushConfigToServer() => _configSync.pushConfigToServer();
  Future<void> pullConfigFromServer() => _configSync.pullConfigFromServer();

  Future<void> pushAuditToServer(int auditId) =>
      _auditSync.pushAuditToServer(auditId);
  Future<Map<int, LockedProcessInfo>> getLockedProcessesForCurrentCycle({
    String? targetYear,
  }) => _auditSync.getLockedProcessesForCurrentCycle(targetYear: targetYear);
  Future<({bool claimed, bool reopened, String? holderName, String? auditNumber})>
  claimProcessForAudit({
    required int auditorId,
    required String auditorName,
    required String auditorUsername,
    required int departmentId,
    required String departmentName,
    required int processId,
    required String processName,
    required String processCode,
    required String plannedDate,
  }) => _auditSync.claimProcessForAudit(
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
  Future<bool> toggleAuditStatus(String auditNumber, {required bool reopen}) =>
      _auditSync.toggleAuditStatus(auditNumber, reopen: reopen);
  Future<bool> releaseAuditLock(String auditNumber) =>
      _auditSync.releaseAuditLock(auditNumber);
  Future<({bool claimed, String? requestNumber, String? requesterName})>
  claimNonConformityForCar({
    required String auditNumber,
    required int itemNumber,
    required String requesterName,
    required String requesterUsername,
    required String description,
  }) => _auditSync.claimNonConformityForCar(
    auditNumber: auditNumber,
    itemNumber: itemNumber,
    requesterName: requesterName,
    requesterUsername: requesterUsername,
    description: description,
  );
  Future<List<ServerAuditSummary>> loadAllAuditsForManager() =>
      _auditSync.loadAllAuditsForManager();
  Future<void> pushCorrectiveActionToServer(CorrectiveActionModel car) =>
      _auditSync.pushCorrectiveActionToServer(car);
  Future<List<CorrectiveActionModel>> loadAllCorrectiveActionsFromServer({
    String? requesterUsername,
  }) => _auditSync.loadAllCorrectiveActionsFromServer(
    requesterUsername: requesterUsername,
  );
  String? consumeClaimedAuditNumber(int processId) =>
      _auditSync.consumeClaimedAuditNumber(processId);
  String? consumeClaimedCarNumber(String auditNumber) =>
      _auditSync.consumeClaimedCarNumber(auditNumber);
  Future<String> getNextCorrectiveActionNumber() =>
      _auditSync.getNextCorrectiveActionNumber();
  Future<List<AuditModel>> loadAllSavedAuditsMerged() =>
      _auditSync.loadAllSavedAuditsMerged();
  Future<int?> ensureAuditInLocalDbByNumber(String auditNumber) =>
      _auditSync.ensureAuditInLocalDbByNumber(auditNumber);
  Future<List<NonConformityItemSummary>> loadAllNonConformityItems() =>
      _auditSync.loadAllNonConformityItems();
}
