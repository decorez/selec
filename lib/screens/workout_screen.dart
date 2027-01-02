import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dummy_exercises.dart';
import '../models/workout.dart';
import '../providers/rest_timer_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/rename_dialog.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  //TODO: 1. simpen workout terakhir biar layar ga kedip kosong pas animasi nutup
  Workout? _lastWorkout;

  //TODO: 2. ganti nama workout lewat dialog
  Future<void> _rename(WorkoutProvider provider, Workout workout) async {
    final newName = await showRenameDialog(context, workout.name);
    if (newName != null) provider.renameWorkout(newName);
  }

  //TODO: 3. pas Finish: set yang reps-nya udah diisi tapi belum dicentang, tanya user mau dihitung atau dibuang
  Future<void> _finish(WorkoutProvider provider) async {
    final filled = provider.filledUnfinishedSets;
    var countFilled = true;

    if (filled > 0) {
      final choice = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Unchecked sets'),
          content: Text(
            '$filled set(s) have reps but are not checked. Count them as done?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Remove them'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Count them'),
            ),
          ],
        ),
      );
      if (choice == null) return;
      countFilled = choice;
    } else if (provider.completedSets == 0) {
      //TODO: 8. belum ada satu pun set yang selesai, kasih tau kalau workout ini ga bakal disimpen
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Finish workout?'),
          content: const Text(
            'No sets are completed yet, so this workout will not be saved.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep going'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Finish'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    if (!mounted) return;
    Navigator.pop(context);
    provider.finishWorkout(countFilledSets: countFilled);
  }

  //TODO: 4. konfirmasi dulu sebelum workout dibuang
  Future<void> _discard(WorkoutProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard workout?'),
        content: const Text('This workout will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Navigator.pop(context);
    provider.discardWorkout();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final active = provider.active;
    if (active != null) _lastWorkout = active;
    final workout = active ?? _lastWorkout;

    if (workout == null) {
      return const Scaffold();
    }

    //TODO: 9. timer istirahat cuma hidup selama layar workout dibuka, jadi ga perlu didaftarin di main.dart
    return ChangeNotifierProvider(
      create: (_) => RestTimerProvider(),
      child: PopScope(
      //TODO: 5. kalau keluar layar tapi workout masih kosong, otomatis dibuang
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && active != null && active.exercises.isEmpty) {
          provider.discardWorkout();
        }
      },
      child: Scaffold(
        bottomNavigationBar: const _RestTimerBar(),
        appBar: AppBar(
          //TODO: 6. judul bisa diketuk buat ganti nama workout
          title: InkWell(
            onTap: () => _rename(provider, workout),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(workout.name, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.edit_outlined, size: 18),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => _finish(provider),
              child: const Text('Finish'),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'discard') _discard(provider);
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
      ),
      ),
    );
  }

  //TODO: 7. pilih exercise dari daftar buat ditambah ke workout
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
                //TODO: 10. pas set baru dicentang (bukan pas dilepas), langsung mulai timer istirahat
                onToggle: () {
                  final wasDone = exercise.sets[s].done;
                  provider.toggleSet(exerciseIndex, s);
                  if (!wasDone) context.read<RestTimerProvider>().start();
                },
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

  //TODO: 1. tiap user ngetik, nilainya langsung disimpen ke workout yang lagi jalan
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
      onChanged: (value) {
        onChanged(value);
        context.read<WorkoutProvider>().saveActiveDraft();
      },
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

//TODO: 11. bar timer istirahat di bawah layar, cuma muncul kalau timer lagi jalan
class _RestTimerBar extends StatelessWidget {
  const _RestTimerBar();

  String _format(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<RestTimerProvider>();
    if (!timer.isRunning) return const SizedBox.shrink();

    return SafeArea(
      child: Container(
        color: AppColors.cardHighlight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: (timer.remaining / timer.total).clamp(0.0, 1.0).toDouble(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined),
                  const SizedBox(width: 8),
                  Text(
                    'Rest ${_format(timer.remaining)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => timer.adjust(-15),
                    child: const Text('-15s'),
                  ),
                  TextButton(
                    onPressed: () => timer.adjust(15),
                    child: const Text('+15s'),
                  ),
                  FilledButton(
                    onPressed: timer.skip,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}