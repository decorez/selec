
import 'package:sqflite/sqflite.dart';

import '../data/database/database_helper.dart';
import '../data/dummy_exercises.dart';
import '../models/exercise.dart';

class ExerciseRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<void> seedExercises() async {
    final db = await _databaseHelper.database;

    final batch = db.batch();

    for (final exercise in dummyExercises) {
      batch.insert(
        'exercises',
        {
          'id': exercise.id,
          'name': exercise.name,
          'muscle_group': exercise.muscleGroup,
          'equipment': exercise.equipment,
          'instructions': exercise.instructions,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Exercise>> getAllExercises() async {
    final db = await _databaseHelper.database;

    final results = await db.query(
      'exercises',
      orderBy: 'name ASC',
    );

    return results.map((row) {
      return Exercise(
        id: row['id'] as String,
        name: row['name'] as String,
        muscleGroup: row['muscle_group'] as String,
        equipment: row['equipment'] as String,
        instructions: row['instructions'] as String,
      );
    }).toList();
  }

  Future<Exercise?> getExerciseById(String id) async {
    final db = await _databaseHelper.database;

    final results = await db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;

    final row = results.first;

    return Exercise(
      id: row['id'] as String,
      name: row['name'] as String,
      muscleGroup: row['muscle_group'] as String,
      equipment: row['equipment'] as String,
      instructions: row['instructions'] as String,
    );
  }

  Future<int> getExerciseCount() async {
  final db = await _databaseHelper.database;

  final result = await db.rawQuery(
    'SELECT COUNT(*) AS total FROM exercises',
  );

  return Sqflite.firstIntValue(result) ?? 0;
}


  // Get all favorite exercise IDs from SQLite.
  Future<Set<String>> getFavoriteIds() async {
    final db = await _databaseHelper.database;

    final results = await db.query('favorites');

    return results
        .map((row) => row['exercise_id'] as String)
        .toSet();
  }

  // Import old favorites into SQLite.
  Future<void> addFavoriteIds(Set<String> ids) async {
    final db = await _databaseHelper.database;

    await db.transaction((txn) async {
      for (final id in ids) {
        // Only import IDs that still exist in the exercises table.
        final exercise = await txn.query(
          'exercises',
          columns: ['id'],
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );

        if (exercise.isNotEmpty) {
          await txn.insert(
            'favorites',
            {'exercise_id': id},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }
    });
  }

  // Add or remove one favorite.
  Future<void> setFavorite(String id, bool isFavorite) async {
    final db = await _databaseHelper.database;

    if (isFavorite) {
      await db.insert(
        'favorites',
        {'exercise_id': id},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'favorites',
        where: 'exercise_id = ?',
        whereArgs: [id],
      );
    }
  }

}
