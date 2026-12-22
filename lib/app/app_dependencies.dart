import 'dart:async';

import '../core/database/app_database.dart';
import '../core/sync/server_sync_service.dart';
import '../core/utils/arabic_pdf_service.dart';
import '../features/Audit_Report/data/data_sources/audit_report_local_data_source.dart';
import '../features/Audit_Report/data/repositories/audit_report_repository_impl.dart';
import '../features/Audit_Report/domain/usecases/load_or_init_audit_report_usecase.dart';
import '../features/Audit_Report/domain/usecases/save_audit_report_usecase.dart';
import '../features/Corrective_Action/data/data_sources/corrective_action_local_data_source.dart';
import '../features/Corrective_Action/data/repositories/corrective_action_repository_impl.dart';
import '../features/Corrective_Action/domain/usecases/create_corrective_action_usecase.dart';
import '../features/Corrective_Action/domain/usecases/get_all_corrective_actions_usecase.dart';
import '../features/Corrective_Action/domain/usecases/save_corrective_action_usecase.dart';
import '../features/List_of_questions/data/data_sources/questions_local_data_source.dart';
import '../features/List_of_questions/data/repositories/questions_repository_impl.dart';
import '../features/List_of_questions/domain/usecases/create_or_load_audit_usecase.dart';
import '../features/List_of_questions/domain/usecases/get_user_audits_usecase.dart';
import '../features/List_of_questions/domain/usecases/save_questions_usecase.dart';
import '../features/Manager_Dashboard/data/data_sources/manager_local_data_source.dart';
import '../features/Selection Page/data/data_sources/selection_local_data_source.dart';
import '../features/Selection Page/data/repositories/selection_repository_impl.dart';
import '../features/Selection Page/domain/usecases/get_departments_with_processes_usecase.dart';
import '../features/Signin/data/data_sources/auth_local_data_source.dart';
import '../features/Signin/data/repositories/auth_repository_impl.dart';
import '../features/Signin/domain/repositories/auth_repository.dart';
import '../features/Signin/domain/usecases/login_usecase.dart';
import '../shared/entities/user_entity.dart';

/// Composition root: builds all data sources, repositories and use cases.
class AppDependencies {
  final ServerSyncService syncService;
  final ManagerLocalDataSource managerDataSource;
  final AuthRepository authRepository;
  final UserEntity? initialUser;
  final LoginUseCase loginUseCase;
  final GetDepartmentsWithProcessesUseCase getDepartmentsUseCase;
  final CreateOrLoadAuditUseCase createOrLoadAuditUseCase;
  final SaveQuestionsUseCase saveQuestionsUseCase;
  final GetUserAuditsUseCase getUserAuditsUseCase;
  final LoadOrInitAuditReportUseCase loadOrInitAuditReportUseCase;
  final SaveAuditReportUseCase saveAuditReportUseCase;
  final GetAllCorrectiveActionsUseCase getAllCorrectiveActionsUseCase;
  final CreateCorrectiveActionUseCase createCorrectiveActionUseCase;
  final SaveCorrectiveActionUseCase saveCorrectiveActionUseCase;

  const AppDependencies._({
    required this.syncService,
    required this.managerDataSource,
    required this.authRepository,
    required this.initialUser,
    required this.loginUseCase,
    required this.getDepartmentsUseCase,
    required this.createOrLoadAuditUseCase,
    required this.saveQuestionsUseCase,
    required this.getUserAuditsUseCase,
    required this.loadOrInitAuditReportUseCase,
    required this.saveAuditReportUseCase,
    required this.getAllCorrectiveActionsUseCase,
    required this.createCorrectiveActionUseCase,
    required this.saveCorrectiveActionUseCase,
  });

  static Future<AppDependencies> init() async {
    AppDatabase.ensureInitializedForDesktop();
    final db = AppDatabase.instance;
    await db.database;
    final syncService = ServerSyncService(db);

    unawaited(ArabicPdfService.getArabicTheme());
    unawaited(syncService.syncPendingAudits());

    final authRepo = AuthRepositoryImpl(
      AuthLocalDataSourceImpl(db, syncService),
    );
    final initialUser = await authRepo.getSavedSession();
    final selectionRepo = SelectionRepositoryImpl(
      SelectionLocalDataSourceImpl(db),
    );
    final questionsRepo = QuestionsRepositoryImpl(
      QuestionsLocalDataSourceImpl(db, syncService),
    );
    final reportRepo = AuditReportRepositoryImpl(
      AuditReportLocalDataSourceImpl(db, syncService),
    );
    final carRepo = CorrectiveActionRepositoryImpl(
      CorrectiveActionLocalDataSourceImpl(db, syncService),
    );

    return AppDependencies._(
      syncService: syncService,
      managerDataSource: ManagerLocalDataSource(db, syncService),
      authRepository: authRepo,
      initialUser: initialUser,
      loginUseCase: LoginUseCase(authRepo),
      getDepartmentsUseCase: GetDepartmentsWithProcessesUseCase(selectionRepo),
      createOrLoadAuditUseCase: CreateOrLoadAuditUseCase(questionsRepo),
      saveQuestionsUseCase: SaveQuestionsUseCase(questionsRepo),
      getUserAuditsUseCase: GetUserAuditsUseCase(questionsRepo),
      loadOrInitAuditReportUseCase: LoadOrInitAuditReportUseCase(reportRepo),
      saveAuditReportUseCase: SaveAuditReportUseCase(reportRepo),
      getAllCorrectiveActionsUseCase: GetAllCorrectiveActionsUseCase(carRepo),
      createCorrectiveActionUseCase: CreateCorrectiveActionUseCase(carRepo),
      saveCorrectiveActionUseCase: SaveCorrectiveActionUseCase(carRepo),
    );
  }
}
