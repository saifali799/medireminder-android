import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/medication.dart';

class MedicationRepository {
  final AppDatabase _appDatabase;

  MedicationRepository({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<int> insertMedication(Medication medication) async {
    final db = await _appDatabase.database;
    return db.insert(
      'medications',
      medication.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Medication>> getAllMedications() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'medications',
      orderBy: 'time_minutes ASC, name ASC',
    );
    return rows.map(Medication.fromMap).toList();
  }

  Future<Medication?> getMedicationById(int id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Medication.fromMap(rows.first);
  }

  Future<int> updateMedication(Medication medication) async {
    if (medication.id == null) {
      throw ArgumentError('Cannot update Medication without an id.');
    }
    final db = await _appDatabase.database;
    return db.update(
      'medications',
      medication.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [medication.id],
    );
  }

  Future<int> deleteMedication(int id) async {
    final db = await _appDatabase.database;
    return db.delete(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setDoseStatus({
    required int medicationId,
    required String scheduledDate,
    required String status,
    int? takenAtEpoch,
  }) async {
    final db = await _appDatabase.database;
    final existing = await db.query(
      'dose_logs',
      where: 'medication_id = ? AND scheduled_date = ?',
      whereArgs: [medicationId, scheduledDate],
      limit: 1,
    );

    final values = {
      'medication_id': medicationId,
      'scheduled_date': scheduledDate,
      'status': status,
      'taken_at_epoch': takenAtEpoch,
    };

    if (existing.isEmpty) {
      await db.insert('dose_logs', values);
    } else {
      await db.update(
        'dose_logs',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<Map<int, String>> getDoseStatusesForDate(String scheduledDate) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'dose_logs',
      columns: ['medication_id', 'status'],
      where: 'scheduled_date = ?',
      whereArgs: [scheduledDate],
    );
    return {
      for (final row in rows)
        row['medication_id'] as int: row['status'] as String,
    };
  }
}
