import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/exercise.dart';
import '../models/workout.dart';

class WorkoutProvider extends ChangeNotifier {
  static const String _storageKey = 'workout_history';

  //TODO: 5. key buat nyimpen workout yang lagi jalan, biar ga ilang pas app ditutup
  static const String _activeKey = 'active_workout';

  Workout? _active;
  final List<Workout> _history = [];

  Workout? get active => _active;
  bool get hasActive => _active != null;
  List<Workout> get history => List.unmodifiable(_history);

  //TODO: 6. hitung set yang belum dicentang, dipake buat konfirmasi pas Finish
  int get unfinishedSets {
    final workout = _active;
    if (workout == null) return 0;
    return workout.exercises
        .expand((e) => e.sets)
        .where((s) => !s.done)
        .length;
  }

  int get completedSets => _active?.totalSets ?? 0;

  //TODO: 15. hitung set yang reps-nya udah diisi tapi belum dicentang (bisa jadi user lupa)
  int get filledUnfinishedSets {
    final workout = _active;
    if (workout == null) return 0;
    return workout.exercises
        .expand((e) => e.sets)
        .where((s) => !s.done && s.reps > 0)
        .length;
  }

  //TODO: 12. ambil riwayat satu exercise dari semua workout yang udah selesai, terbaru dulu
  List<ExerciseLog> logsFor(String exerciseId) {
    final logs = <ExerciseLog>[];
    for (final workout in _history) {
      final doneSets = workout.exercises
          .where((e) => e.exerciseId == exerciseId)
          .expand((e) => e.sets)
          .where((s) => s.done)
          .toList();
      if (doneSets.isNotEmpty) {
        logs.add(ExerciseLog(date: workout.startedAt, sets: doneSets));
      }
    }
    return logs;
  }

  //TODO: 13. set terbaik (PR): beban terberat, kalau beban sama ambil reps terbanyak
  WorkoutSet? bestSetFor(String exerciseId) {
    WorkoutSet? best;
    for (final log in logsFor(exerciseId)) {
      for (final set in log.sets) {
        final isBetter = best == null ||
            set.weight > best.weight ||
            (set.weight == best.weight && set.reps > best.reps);
        if (isBetter) best = set;
      }
    }
    return best;
  }

  //TODO: 17. hitung streak: berapa hari berturut-turut ada workout selesai, dihitung mundur dari hari ini
  int get streak {
    final days = _history
        .map((w) => DateTime(w.startedAt.year, w.startedAt.month, w.startedAt.day))
        .toSet();

    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);

    // hari ini belum latihan tapi kemarin iya, streak masih dianggap jalan
    if (!days.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  //TODO: 1. hitung total volume dari 1 week workout
  double get weeklyVolume {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return _history
        .where((w) => w.startedAt.isAfter(since))
        .fold(0.0, (sum, w) => sum + w.totalVolume);
  }

  //TODO: 2. load workout dari device, workout yang lagi jalan ikut dimuat
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    _history
      ..clear()
      ..addAll(
        raw.map((s) => Workout.fromJson(jsonDecode(s) as Map<String, dynamic>)),
      );

    final activeRaw = prefs.getString(_activeKey);
    if (activeRaw != null) {
      try {
        _active = Workout.fromJson(
          jsonDecode(activeRaw) as Map<String, dynamic>,
        );
      } catch (_) {
        // data workout yang lagi jalan rusak, buang aja
        await prefs.remove(_activeKey);
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _history.map((w) => jsonEncode(w.toJson())).toList(),
    );
  }

  //TODO: 7. simpen workout yang lagi jalan (kalau null berarti kunci dihapus)
  Future<void> _saveActive() async {
    final prefs = await SharedPreferences.getInstance();
    final workout = _active;
    if (workout == null) {
      await prefs.remove(_activeKey);
    } else {
      await prefs.setString(_activeKey, jsonEncode(workout.toJson()));
    }
  }

  /// Dipanggil dari layar saat user ngetik beban/reps (tanpa refresh tampilan).
  void saveActiveDraft() {
    _saveActive();
  }

  //TODO: 8. nama default workout ngikutin jam mulainya
  String _defaultName() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning Workout';
    if (hour < 17) return 'Afternoon Workout';
    return 'Evening Workout';
  }

  //TODO: 3. start workout
  void startWorkout() {
    if (_active != null) return;
    _active = Workout(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _defaultName(),
      startedAt: DateTime.now(),
    );
    notifyListeners();
    _saveActive();
  }

  //TODO: 9. ganti nama workout yang lagi jalan
  void renameWorkout(String name) {
    final workout = _active;
    if (workout == null || name.trim().isEmpty) return;
    workout.name = name.trim();
    notifyListeners();
    _saveActive();
  }

  //TODO: 10. ganti nama workout yang udah ada di riwayat
  void renameHistoryWorkout(Workout workout, String name) {
    if (name.trim().isEmpty) return;
    workout.name = name.trim();
    notifyListeners();
    _save();
  }

  //TODO: 16. hapus satu workout dari riwayat, terus simpen lagi daftar barunya
  void deleteHistoryWorkout(Workout workout) {
    _history.remove(workout);
    notifyListeners();
    _save();
  }

  void addExercise(Exercise exercise) {
    startWorkout();
    _active!.exercises.add(
      WorkoutExercise(exerciseId: exercise.id, name: exercise.name),
    );
    notifyListeners();
    _saveActive();
  }

  void removeExercise(int exerciseIndex) {
    _active?.exercises.removeAt(exerciseIndex);
    notifyListeners();
    _saveActive();
  }

  //TODO: 4. tambah set baru dengan weight dari reps sblmnya
  void addSet(int exerciseIndex) {
    final sets = _active!.exercises[exerciseIndex].sets;
    sets.add(
      sets.isEmpty
          ? WorkoutSet()
          : WorkoutSet(weight: sets.last.weight, reps: sets.last.reps),
    );
    notifyListeners();
    _saveActive();
  }

  void removeSet(int exerciseIndex, int setIndex) {
    _active!.exercises[exerciseIndex].sets.removeAt(setIndex);
    notifyListeners();
    _saveActive();
  }

  void toggleSet(int exerciseIndex, int setIndex) {
    final set = _active!.exercises[exerciseIndex].sets[setIndex];
    set.done = !set.done;
    notifyListeners();
    _saveActive();
  }

  Future<void> finishWorkout({bool countFilledSets = true}) async {
    final workout = _active;
    if (workout == null) return;
    _active = null;

    //TODO: 14. set yang reps-nya udah diisi tapi lupa dicentang: dihitung selesai atau dibuang, sesuai pilihan user
    if (countFilledSets) {
      for (final set in workout.exercises.expand((e) => e.sets)) {
        if (!set.done && set.reps > 0) set.done = true;
      }
    }

    //TODO: 11. buang set yang belum dicentang, exercise yang jadi kosong ikut dibuang
    for (final exercise in workout.exercises) {
      exercise.sets.removeWhere((s) => !s.done);
    }
    workout.exercises.removeWhere((e) => e.sets.isEmpty);

    if (workout.exercises.isNotEmpty) {
      workout.endedAt = DateTime.now();
      _history.insert(0, workout);
      await _save();
    }
    await _saveActive();
    notifyListeners();
  }

  void discardWorkout() {
    _active = null;
    notifyListeners();
    _saveActive();
  }
}