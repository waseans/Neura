import 'package:sqflite/sqflite.dart';

import '../../domain/repositories/capture_repository.dart';
import '../datasources/local/database_helper.dart';
import '../models/recording_model.dart';

/// The concrete implementation of the [CaptureRepository] contract.
///
/// This class is responsible ONLY for local SQLite database operations
/// related to recordings.
class CaptureRepositoryImpl implements CaptureRepository {
  final DatabaseHelper _dbHelper;

  CaptureRepositoryImpl({required DatabaseHelper dbHelper})
    : _dbHelper = dbHelper;

  @override
  Future<List<RecordingModel>> getRecentRecordings() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recordings',
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => RecordingModel.fromMap(maps[i]));
  }

  @override
  Future<void> saveRecording(RecordingModel recording) async {
    final db = await _dbHelper.database;
    await db.insert(
      'recordings',
      recording.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteRecording(String id) async {
    final db = await _dbHelper.database;
    await db.delete('recordings', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> updateRecording(RecordingModel recording) async {
    final db = await _dbHelper.database;
    await db.update(
      'recordings',
      recording.toMap(),
      where: 'id = ?',
      whereArgs: [recording.id],
    );
  }
}
