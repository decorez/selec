import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dummy_exercises.dart';
import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

// TODO: 1. tambah rest timer
// TODO: 2. tampilakn durasi workout di appbar
// TODO: 3. confirmation sblm hapus workout

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final workout = provider.active;

    if (workout == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout')),
        body: const Center(child: Text('No active workout')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.name),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.finishWorkout();
            },
            child: const Text('Finish'),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'discard') {
                Navigator.pop(context);
                provider.discardWorkout();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'discard', child: Text('Discard workout')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (workout.exercises.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Add an exercise to get started.')),
            ),
          for (var i = 0; i < workout.exercises.length; i++)
            _ExerciseCard(
              key: ObjectKey(workout.exercises[i]),
              exerciseIndex: i,
              exercise: workout.exercises[i],
            ),
          OutlinedButton.icon(
            onPressed: () => _pickExercise(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Exercise'),
          ),
        ],
      ),
    );
  }

  void _pickExercise(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      builder: (sheetContext) {
        return ListView(
          children: [
            for (final e in dummyExercises)
              ListTile(
                leading: const Icon(Icons.fitness_center),
                title: Text(e.name),
                subtitle: Text('${e.muscleGroup} • ${e.equipment}'),
                onTap: () {
                  context.read<WorkoutProvider>().addExercise(e);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        );
      },
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final int exerciseIndex;
  final WorkoutExercise exercise;

  const _ExerciseCard({
    super.key,
    required this.exerciseIndex,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<WorkoutProvider>();

    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove exercise',
                  onPressed: () => provider.removeExercise(exerciseIndex),
                ),
              ],
            ),
            const _SetHeader(),
            for (var s = 0; s < exercise.sets.length; s++)
              _SetRow(
                key: ObjectKey(exercise.sets[s]),
                index: s,
                set: exercise.sets[s],
                onToggle: () => provider.toggleSet(exerciseIndex, s),
                onDelete: () => provider.removeSet(exerciseIndex, s),
              ),
            TextButton.icon(
              onPressed: () => provider.addSet(exerciseIndex),
              icon: const Icon(Icons.add),
              label: const Text('Add Set'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetHeader extends StatelessWidget {
  const _SetHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 32, child: Text('SET', style: style)),
          Expanded(child: Center(child: Text('KG', style: style))),
          const SizedBox(width: 8),
          Expanded(child: Center(child: Text('REPS', style: style))),
          const SizedBox(width: 96),
        ],
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  final int index;
  final WorkoutSet set;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _SetRow({
    super.key,
    required this.index,
    required this.set,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late final TextEditingController _weight = TextEditingController(
    text: widget.set.weight == 0 ? '' : formatWeight(widget.set.weight),
  );
  late final TextEditingController _reps = TextEditingController(
    text: widget.set.reps == 0 ? '' : widget.set.reps.toString(),
  );

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    ValueChanged<String> onChanged, {
    required bool decimal,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      textAlign: TextAlign.center,
      decoration: const InputDecoration(
        isDense: true,
        border: OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 32, child: Text('${widget.index + 1}')),
          Expanded(
            child: _field(
              _weight,
              (v) => widget.set.weight =
                  double.tryParse(v.replaceAll(',', '.')) ?? 0,
              decimal: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _field(
              _reps,
              (v) => widget.set.reps = int.tryParse(v) ?? 0,
              decimal: false,
            ),
          ),
          IconButton(
            icon: Icon(
              widget.set.done
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
            ),
            tooltip: 'Mark set as done',
            onPressed: widget.onToggle,
          ),
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Remove set',
            onPressed: widget.onDelete,
          ),
        ],
      ),
    );
  }
}