import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../utils/password_helper.dart';
import 'server_seed_data.dart';

/// Manages the central SQLite database and file uploads directory.
class ServerDatabase {
  final Database db;
  final Directory dataDir;
  final Directory uploadsDir;

  ServerDatabase._({
    required this.db,
    required this.dataDir,
    required this.uploadsDir,
  });

  static const String defaultCycle = '2026-H1';

  /// Opens (or creates) `giza_server_data/giza_server.db` next to the executable
  /// (or in [customDataDir] when specified, e.g. for tests).
  factory ServerDatabase.open({String? customDataDir}) {
    final baseDir = customDataDir ??
        p.join(p.dirname(Platform.resolvedExecutable), 'giza_server_data');
    final dataDir = Directory(baseDir)..createSync(recursive: true);
    final uploadsDir = Directory(p.join(dataDir.path, 'uploads'))
      ..createSync(recursive: true);

    final db = sqlite3.open(p.join(dataDir.path, 'giza_server.db'));
    db.execute('PRAGMA foreign_keys = ON;');
    db.execute('PRAGMA journal_mode = WAL;');

    final instance = ServerDatabase._(
      db: db,
      dataDir: dataDir,
      uploadsDir: uploadsDir,
    );
    instance._createTables();
    instance._seedIfEmpty();
    instance._migratePlainTextPasswords();
    return instance;
  }

  void _createTables() {
    db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        role TEXT NOT NULL,
        title TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS processes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        department_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        description TEXT NOT NULL,
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS audits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_number TEXT NOT NULL UNIQUE,
        auditor_id INTEGER NOT NULL,
        auditor_name TEXT NOT NULL,
        auditor_username TEXT NOT NULL DEFAULT '',
        department_id INTEGER NOT NULL,
        department_name TEXT NOT NULL,
        process_id INTEGER NOT NULL,
        process_name TEXT NOT NULL,
        process_code TEXT NOT NULL,
        planned_date TEXT NOT NULL,
        actual_date TEXT NOT NULL,
        auditee_name TEXT NOT NULL,
        status TEXT NOT NULL,
        audit_cycle TEXT NOT NULL DEFAULT '2026-H1',
        form_code TEXT NOT NULL DEFAULT 'QSE:04 / F:06',
        form_date TEXT NOT NULL DEFAULT '15/08/2018',
        form_retention TEXT NOT NULL DEFAULT '1 year',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS question_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL,
        item_number INTEGER NOT NULL,
        requirement TEXT NOT NULL,
        is_compliant INTEGER,
        physical_evidence TEXT NOT NULL,
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS audit_reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL UNIQUE,
        form_code TEXT NOT NULL DEFAULT 'QSE:04 / F:10',
        form_date TEXT NOT NULL DEFAULT '15/08/2018',
        form_retention TEXT NOT NULL DEFAULT '2 Years',
        audit_number TEXT NOT NULL DEFAULT '',
        audit_date TEXT NOT NULL DEFAULT '',
        process_name TEXT NOT NULL,
        department_name TEXT NOT NULL,
        audit_team TEXT NOT NULL,
        opening_attendees TEXT NOT NULL,
        closing_attendees TEXT NOT NULL,
        process_owner TEXT NOT NULL,
        process_owner_title TEXT NOT NULL,
        non_conformities_count INTEGER NOT NULL,
        summary TEXT NOT NULL,
        positive_notes TEXT NOT NULL,
        strengths TEXT NOT NULL,
        improvement_opportunities TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS corrective_actions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER,
        audit_number TEXT NOT NULL DEFAULT '',
        nc_key TEXT NOT NULL DEFAULT '',
        form_code TEXT NOT NULL DEFAULT 'QSE:03 / F: 01',
        form_date TEXT NOT NULL DEFAULT '15/08/2018',
        form_retention TEXT NOT NULL DEFAULT '2 years',
        request_number TEXT NOT NULL UNIQUE,
        request_date TEXT NOT NULL,
        source_internal_audit INTEGER NOT NULL DEFAULT 0,
        source_internal_audit_no TEXT NOT NULL DEFAULT '',
        source_customer_complaints INTEGER NOT NULL DEFAULT 0,
        source_customer_complaints_no TEXT NOT NULL DEFAULT '',
        source_management_review INTEGER NOT NULL DEFAULT 0,
        source_management_review_no TEXT NOT NULL DEFAULT '',
        source_work_env INTEGER NOT NULL DEFAULT 0,
        source_non_conforming INTEGER NOT NULL DEFAULT 0,
        source_employee_notes INTEGER NOT NULL DEFAULT 0,
        non_conformity_description TEXT NOT NULL DEFAULT '',
        requester_name TEXT NOT NULL DEFAULT '',
        requester_username TEXT NOT NULL DEFAULT '',
        requester_signature TEXT NOT NULL DEFAULT '',
        immediate_action TEXT NOT NULL DEFAULT '',
        root_cause TEXT NOT NULL DEFAULT '',
        corrective_action_taken TEXT NOT NULL DEFAULT '',
        responsible_person TEXT NOT NULL DEFAULT '',
        responsible_signature TEXT NOT NULL DEFAULT '',
        expected_date TEXT NOT NULL DEFAULT '',
        followup_date_1 TEXT NOT NULL DEFAULT '',
        followup_date_2 TEXT NOT NULL DEFAULT '',
        followup_status TEXT NOT NULL DEFAULT '',
        completion_date TEXT NOT NULL DEFAULT '',
        followup_person TEXT NOT NULL DEFAULT '',
        verification_evidence TEXT NOT NULL DEFAULT '',
        manager_opinion TEXT NOT NULL DEFAULT '',
        closing_date TEXT NOT NULL DEFAULT '',
        manager_signature TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE SET NULL
      );

      CREATE TABLE IF NOT EXISTS review_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL,
        audit_number TEXT NOT NULL DEFAULT '',
        page_type TEXT NOT NULL,
        field_key TEXT NOT NULL,
        field_label TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL,
        author_name TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        UNIQUE(audit_id, page_type, field_key),
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS sessions (
        token TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL,
        username TEXT NOT NULL,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipient_username TEXT NOT NULL,
        sender_name TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        audit_number TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      );
    ''');

    final carCols = db
        .select('PRAGMA table_info(corrective_actions)')
        .map((r) => r['name'] as String)
        .toSet();
    if (!carCols.contains('nc_key')) {
      db.execute(
        "ALTER TABLE corrective_actions ADD COLUMN nc_key TEXT NOT NULL DEFAULT ''",
      );
    }

    db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS idx_car_nc_key
        ON corrective_actions(nc_key) WHERE nc_key != '';
    ''');
  }

  void _seedIfEmpty() {
    final userCount =
        db.select('SELECT COUNT(*) AS cnt FROM users').first['cnt'] as int;
    if (userCount == 0) {
      final stmt = db.prepare(
        'INSERT INTO users (username, password, full_name, role, title) VALUES (?, ?, ?, ?, ?)',
      );
      for (final u in ServerSeedData.users) {
        stmt.execute([
          u['username'],
          PasswordHelper.hash(u['password']!),
          u['full_name'],
          u['role'],
          u['title'],
        ]);
      }
      stmt.dispose();
    }

    final deptCount =
        db.select('SELECT COUNT(*) AS cnt FROM departments').first['cnt'] as int;
    if (deptCount == 0) {
      final deptStmt = db.prepare(
        'INSERT INTO departments (name, icon_key) VALUES (?, ?)',
      );
      final procStmt = db.prepare(
        'INSERT INTO processes (department_id, name, code, description) VALUES (?, ?, ?, ?)',
      );
      for (final dept in ServerSeedData.departments) {
        deptStmt.execute([dept.name, dept.iconKey]);
        final deptId = db.lastInsertRowId;
        for (final proc in dept.processes) {
          procStmt.execute([deptId, proc.name, proc.code, proc.description]);
        }
      }
      deptStmt.dispose();
      procStmt.dispose();
    }

    db.execute(
      "INSERT OR IGNORE INTO settings (key, value) VALUES ('audit_cycle', ?)",
      [defaultCycle],
    );
  }

  void _migratePlainTextPasswords() {
    final rows = db.select('SELECT id, password FROM users');
    final stmt = db.prepare('UPDATE users SET password = ? WHERE id = ?');
    for (final row in rows) {
      final id = row['id'] as int;
      final pwd = (row['password'] as String?) ?? '';
      if (pwd.isNotEmpty && !PasswordHelper.isHashed(pwd)) {
        stmt.execute([PasswordHelper.hash(pwd), id]);
      }
    }
    stmt.dispose();
  }

  String getSetting(String key, String fallback) {
    final rows = db.select('SELECT value FROM settings WHERE key = ?', [key]);
    return rows.isEmpty ? fallback : rows.first['value'] as String;
  }

  void setSetting(String key, String value) {
    db.execute(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      [key, value],
    );
  }

  /// Runs [action] inside an SQLite transaction with automatic rollback on error.
  T transaction<T>(T Function() action) {
    db.execute('BEGIN IMMEDIATE;');
    try {
      final result = action();
      db.execute('COMMIT;');
      return result;
    } catch (_) {
      db.execute('ROLLBACK;');
      rethrow;
    }
  }

  void close() => db.dispose();
}
