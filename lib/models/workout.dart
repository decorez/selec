/// Memformat beban agar 60.0 tampil "60" dan 62.5 tetap "62.5".
String formatWeight(double value) {
  return value % 1 == 0 ? value.toInt().toString() : value.toString();
}

String formatDate(DateTime d) {
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  return '$day/$month/${d.year}';
}

/// Satu baris set dalam workout: beban x repetisi, beserta status selesai.
class WorkoutSet {
  double weight;
  int reps;
  bool done;

  WorkoutSet({this.weight = 0, this.reps = 0, this.done = false});

  Map<String, dynamic> toJson() => {
        'weight': weight,
        'reps': reps,
        'done': done,
      };

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
        weight: (json['weight'] as num).toDouble(),
        reps: json['reps'] as int,
        done: json['done'] as bool,
      );
}

/// Satu exercise di dalam workout, beserta daftar set-nya.
class WorkoutExercise {
  final String exerciseId;
  final String name;
  final List<WorkoutSet> sets;

  WorkoutExercise({
    required this.exerciseId,
    required this.name,
    List<WorkoutSet>? sets,
  }) : sets = sets ?? [WorkoutSet()];

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'name': name,
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) =>
      WorkoutExercise(
        exerciseId: json['exerciseId'] as String,
        name: json['name'] as String,
        sets: (json['sets'] as List)
            .map((s) => WorkoutSet.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

/// Satu sesi workout lengkap.
class Workout {
  final String id;
  String name;
  final DateTime startedAt;
  DateTime? endedAt;
  final List<WorkoutExercise> exercises;

  Workout({
    required this.id,
    required this.name,
    required this.startedAt,
    this.endedAt,
    List<WorkoutExercise>? exercises,
  }) : exercises = exercises ?? [];

  /// Hanya set yang sudah selesai (dicentang) yang dihitung.
  int get totalSets => exercises
      .expand((e) => e.sets)
      .where((s) => s.done)
      .length;

  double get totalVolume => exercises
      .expand((e) => e.sets)
      .where((s) => s.done)
      .fold(0.0, (sum, s) => sum + s.weight * s.reps);

  Duration? get duration => endedAt?.difference(startedAt);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
        id: json['id'] as String,
        name: json['name'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String),
        endedAt: json['endedAt'] == null
            ? null
            : DateTime.parse(json['endedAt'] as String),
        exercises: (json['exercises'] as List)
            .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

//TODO: 1. catatan satu exercise di satu sesi workout, isinya cuma set yang udah dicentang
class ExerciseLog {
  final DateTime date;
  final List<WorkoutSet> sets;

  const ExerciseLog({required this.date, required this.sets});
}