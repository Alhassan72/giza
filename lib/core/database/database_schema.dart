import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseSchema {
  DatabaseSchema._();

  static Future<void> createAllTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        role TEXT NOT NULL,
        title TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS processes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        department_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        description TEXT NOT NULL,
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS audits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_number TEXT NOT NULL,
        auditor_id INTEGER NOT NULL,
        auditor_name TEXT NOT NULL,
        department_id INTEGER NOT NULL,
        department_name TEXT NOT NULL,
        process_id INTEGER NOT NULL,
        process_name TEXT NOT NULL,
        process_code TEXT NOT NULL,
        planned_date TEXT NOT NULL,
        actual_date TEXT NOT NULL,
        auditee_name TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS question_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL,
        item_number INTEGER NOT NULL,
        requirement TEXT NOT NULL,
        is_compliant INTEGER,
        physical_evidence TEXT NOT NULL,
        FOREIGN KEY (audit_id) REFERENCES audits(id) ON DELETE CASCADE
      )
    ''');

    await createAuditReportsTable(db);
    await createCorrectiveActionsTable(db);
    await createAppSettingsTable(db);
    await createReviewNotesTable(db);
    await createNotificationsTable(db);
    await ensureAuditSyncColumns(db);
    await ensureAuditReportColumns(db);
    await ensureCorrectiveActionColumns(db);
  }

  static Future<void> _addColumnIfMissing(
    Database db,
    String table,
    Set<String> existingCols,
    String column,
    String definition,
  ) async {
    if (!existingCols.contains(column)) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  static Future<void> ensureAuditReportColumns(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(audit_reports)');
    final names = cols.map((c) => c['name'] as String).toSet();
    await _addColumnIfMissing(
      db,
      'audit_reports',
      names,
      'form_code',
      "TEXT NOT NULL DEFAULT 'QSE:04 / F:10'",
    );
    await _addColumnIfMissing(
      db,
      'audit_reports',
      names,
      'form_date',
      "TEXT NOT NULL DEFAULT '15/08/2018'",
    );
    await _addColumnIfMissing(
      db,
      'audit_reports',
      names,
      'form_retention',
      "TEXT NOT NULL DEFAULT '2 Years'",
    );
    await _addColumnIfMissing(
      db,
      'audit_reports',
      names,
      'audit_number',
      "TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      db,
      'audit_reports',
      names,
      'audit_date',
      "TEXT NOT NULL DEFAULT ''",
    );
  }

  static Future<void> ensureCorrectiveActionColumns(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(corrective_actions)');
    final names = cols.map((c) => c['name'] as String).toSet();
    await _addColumnIfMissing(
      db,
      'corrective_actions',
      names,
      'requester_username',
      "TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      db,
      'corrective_actions',
      names,
      'form_code',
      "TEXT NOT NULL DEFAULT 'QSE:03 / F: 01'",
    );
    await _addColumnIfMissing(
      db,
      'corrective_actions',
      names,
      'form_date',
      "TEXT NOT NULL DEFAULT '15/08/2018'",
    );
    await _addColumnIfMissing(
      db,
      'corrective_actions',
      names,
      'form_retention',
      "TEXT NOT NULL DEFAULT '2 years'",
    );
  }

  static Future<void> createAppSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  static Future<void> ensureAuditSyncColumns(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(audits)');
    final names = cols.map((c) => c['name'] as String).toSet();
    if (!names.contains('auditor_username')) {
      await db.execute(
        "ALTER TABLE audits ADD COLUMN auditor_username TEXT NOT NULL DEFAULT ''",
      );
    }
    if (!names.contains('audit_cycle')) {
      await db.execute(
        "ALTER TABLE audits ADD COLUMN audit_cycle TEXT NOT NULL DEFAULT '2026-H1'",
      );
    }
    if (!names.contains('sync_status')) {
      await db.execute(
        "ALTER TABLE audits ADD COLUMN sync_status TEXT NOT NULL DEFAULT 'pending'",
      );
    }
    await _addColumnIfMissing(
      db,
      'audits',
      names,
      'form_code',
      "TEXT NOT NULL DEFAULT 'QSE:04 / F:06'",
    );
    await _addColumnIfMissing(
      db,
      'audits',
      names,
      'form_date',
      "TEXT NOT NULL DEFAULT '15/08/2018'",
    );
    await _addColumnIfMissing(
      db,
      'audits',
      names,
      'form_retention',
      "TEXT NOT NULL DEFAULT '1 year'",
    );
  }

  static Future<void> createCorrectiveActionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS corrective_actions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER,
        request_number TEXT NOT NULL,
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
      )
    ''');
  }

  static Future<void> createAuditReportsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS audit_reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        audit_id INTEGER NOT NULL UNIQUE,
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
      )
    ''');
  }

  static Future<void> createReviewNotesTable(Database db) async {
    await db.execute('''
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
      )
    ''');
  }

  static Future<void> createNotificationsTable(Database db) async {
    await db.execute('''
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
      )
    ''');
  }
}
