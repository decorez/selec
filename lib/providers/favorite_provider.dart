import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/exercise_repository.dart';

class FavoriteProvider extends ChangeNotifier {
  static const String _storageKey = 'favorite_ids';
  static const String _migrationKey = 'favorite_ids_migrated_to_sqlite';

  final ExerciseRepository _repository = ExerciseRepository();

  final Set<String> _ids = {};

  Future<void> _writeQueue = Future<void>.value();

  bool isFavorite(String id) => _ids.contains(id);

  Set<String> get ids => Set.unmodifiable(_ids);

  //TODO: 1. Load saved workout favorit dari device
  // Data lama dari SharedPreferences dimigrasikan ke SQLite satu kali.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final alreadyMigrated = prefs.getBool(_migrationKey) ?? false;

    if (!alreadyMigrated) {
      final oldIds = prefs.getStringList(_storageKey) ?? [];

      await _repository.addFavoriteIds(oldIds.toSet());

      await prefs.setBool(_migrationKey, true);
      await prefs.remove(_storageKey);
    }

    final savedIds = await _repository.getFavoriteIds();

    _ids
      ..clear()
      ..addAll(savedIds);

    notifyListeners();
  }

  //TODO: 2. Tambah atau hapus favorit, save list terbaru ke device
  // Sekarang penyimpanan favorit menggunakan SQLite.
  void toggle(String id) {
    final isNowFavorite = !_ids.contains(id);

    if (isNowFavorite) {
      _ids.add(id);
    } else {
      _ids.remove(id);
    }

    notifyListeners();

    _writeQueue = _writeQueue.then((_) async {
      try {
        await _repository.setFavorite(id, isNowFavorite);
      } catch (error, stackTrace) {
        debugPrint('Failed to save favorite: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    });
  }
}
