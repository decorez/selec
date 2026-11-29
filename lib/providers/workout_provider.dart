import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/exercise.dart';
import '../models/workout.dart';

class WorkoutProvider extends ChangeNotifier {
  static const String _storageKey = 'workout_history';

  Workout? _active;
  final List<Workout> _history = [];

  Workout? get active => _active;
  bool get hasActive => _active != null;
  List<Workout> get history => List.unmodifiable(_history);

  //TODO: 1. hitung total volume dari 1 week workout
  double get weeklyVolume {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return _history
        .where((w) => w.startedAt.isAfter(since))
        .fold(0.0, (sum, w) => sum + w.totalVolume);
  }

  //TODO: 2. load workout dari deivce
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    _history
      ..clear()
      ..addAll(
        raw.map((s) => Workout.fromJson(jsonDecode(s) as Map<String, dynamic>)),
      );
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _history.map((w) => jsonEncode(w.toJson())).toList(),
    );
  }

  //TODO: 3. start workout
  void startWorkout() {
    _active ??= Workout(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: 'Workout',
      startedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void addExercise(Exercise exercise) {
    startWorkout();
    _active!.exercises.add(
      WorkoutExercise(exerciseId: exercise.id, name: exercise.name),
    );
    notifyListeners();
  }

  void removeExercise(int exerciseIndex) {
    _active?.exercises.removeAt(exerciseIndex);
    notifyListeners();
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
  }

  void removeSet(int exerciseIndex, int setIndex) {
    _active!.exercises[exerciseIndex].sets.removeAt(setIndex);
    notifyListeners();
  }

  void toggleSet(int exerciseIndex, int setIndex) {
    final set = _active!.exercises[exerciseIndex].sets[setIndex];
    set.done = !set.done;
    notifyListeners();
  }

  Future<void> finishWorkout() async {
    final workout = _active;
    if (workout == null) return;
    _active = null;
    if (workout.exercises.isNotEmpty) {
      workout.endedAt = DateTime.now();
      _history.insert(0, workout);
      await _save();
    }
    notifyListeners();
  }

  void discardWorkout() {
    _active = null;
    notifyListeners();
  }
}