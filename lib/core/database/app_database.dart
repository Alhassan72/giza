import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_schema.dart';
import 'database_seeder.dart';

/// In-memory session database hydrated directly from the central API server.
/// No business data or SQLite file is cached on the user's disk (`C:\`).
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
    return openDatabase(
      inMemoryDatabasePath,
      version: 6,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await DatabaseSchema.createAllTables(db);
        await DatabaseSeeder.seedInitialData(db);
      },
    );
  }
}
