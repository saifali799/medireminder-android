import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';

class LocalReminderService {
  final AppDatabase _db;

  LocalReminderService({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  Future<void> saveSetting(String key, String value) async {
    final db = await _db.database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await _db.database;
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<String> safeScheduleStatusMessage({
    required bool notificationsEnabled,
  }) async {
    if (!notificationsEnabled) {
      return 'Local reminders paused; schedule still saved in SQLite.';
    }
    try {
      return 'Local schedule active (offline mode).';
    } on PlatformException {
      return 'Reminder permission unavailable; app continues offline.';
    }
  }
}