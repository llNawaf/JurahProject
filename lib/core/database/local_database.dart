import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Singleton SQLite helper for the Jurah app.
/// All tables mirror the Supabase schema so service code is a drop-in swap.
class LocalDatabase {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  static Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'jurah_v1.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _createSchema,
    );
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profiles (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL DEFAULT '',
        email TEXT UNIQUE NOT NULL,
        phone TEXT,
        roles TEXT NOT NULL DEFAULT '[]',
        verification_status TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        first_name TEXT NOT NULL DEFAULT '',
        last_name TEXT NOT NULL DEFAULT '',
        date_of_birth TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE healthcare_providers (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        first_name TEXT NOT NULL DEFAULT '',
        last_name TEXT NOT NULL DEFAULT '',
        specialty TEXT,
        license_number TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE provider_patient_links (
        id TEXT PRIMARY KEY,
        provider_id TEXT NOT NULL,
        patient_id TEXT NOT NULL,
        UNIQUE(provider_id, patient_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE medication_plans (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        provider_id TEXT,
        medication_name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        medication_type TEXT NOT NULL DEFAULT 'pills',
        condition TEXT NOT NULL DEFAULT 'no_condition',
        frequency_per_day INTEGER NOT NULL DEFAULT 1,
        schedule_times TEXT NOT NULL DEFAULT '[]',
        duration_days INTEGER NOT NULL DEFAULT 7,
        start_date TEXT NOT NULL,
        end_date TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE doses (
        id TEXT PRIMARY KEY,
        medication_plan_id TEXT NOT NULL,
        patient_id TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'PENDING',
        actioned_at TEXT,
        skipped_reason TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        provider_id TEXT NOT NULL,
        provider_name TEXT NOT NULL DEFAULT '',
        appointment_type TEXT NOT NULL,
        date_time TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE blood_sugar_entries (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        value REAL NOT NULL,
        unit TEXT NOT NULL DEFAULT 'mg/dL',
        timestamp TEXT NOT NULL,
        next_measurement TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE weight_entries (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        value REAL NOT NULL,
        unit TEXT NOT NULL DEFAULT 'kg',
        target_weight REAL,
        timestamp TEXT NOT NULL,
        next_measurement TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE caregiver_links (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        caregiver_user_id TEXT NOT NULL,
        caregiver_name TEXT NOT NULL DEFAULT 'Caregiver',
        status TEXT NOT NULL DEFAULT 'ACTIVE',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invite_codes (
        code TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        expires_at TEXT NOT NULL
      )
    ''');
  }

  // -------------------------------------------------------
  // Utility: decode a profile row's roles field from JSON
  // -------------------------------------------------------
  static Map<String, dynamic> decodeProfileRow(Map<String, dynamic> row) {
    final copy = Map<String, dynamic>.from(row);
    if (copy['roles'] is String) {
      copy['roles'] = json.decode(copy['roles'] as String);
    }
    if (copy['schedule_times'] is String) {
      copy['schedule_times'] = json.decode(copy['schedule_times'] as String);
    }
    return copy;
  }
}
