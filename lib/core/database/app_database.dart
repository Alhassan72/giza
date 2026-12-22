import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_schema.dart';
import 'database_seeder.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static Database? _database;

  static void ensureInitializedForDesktop() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    ensureInitializedForDesktop();
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final dbPath = p.join(dir.path, 'giza_internal_audit.db');

    return openDatabase(
      dbPath,
      version: 6,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await DatabaseSchema.createAllTables(db);
        await DatabaseSeeder.seedInitialData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await DatabaseSchema.createAuditReportsTable(db);
        }
        if (oldVersion < 3) {
          await DatabaseSchema.createCorrectiveActionsTable(db);
        }
        if (oldVersion < 4) {
          await DatabaseSchema.createAppSettingsTable(db);
          await DatabaseSchema.ensureAuditSyncColumns(db);
        }
        if (oldVersion < 5) {
          await DatabaseSchema.ensureCorrectiveActionColumns(db);
        }
        if (oldVersion < 6) {
          await DatabaseSchema.ensureAuditSyncColumns(db);
          await DatabaseSchema.ensureAuditReportColumns(db);
          await DatabaseSchema.ensureCorrectiveActionColumns(db);
        }
      },
      onOpen: (db) async {
        await DatabaseSchema.createAuditReportsTable(db);
        await DatabaseSchema.createCorrectiveActionsTable(db);
        await DatabaseSchema.createAppSettingsTable(db);
        await DatabaseSchema.createReviewNotesTable(db);
        await DatabaseSchema.createNotificationsTable(db);
        await DatabaseSchema.ensureAuditSyncColumns(db);
        await DatabaseSchema.ensureAuditReportColumns(db);
        await DatabaseSchema.ensureCorrectiveActionColumns(db);
      },
    );
  }
}
