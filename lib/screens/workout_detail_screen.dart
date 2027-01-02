import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/rename_dialog.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final Workout workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    //TODO: 1. watch provider biar judul ikut berubah pas workout diganti namanya
    context.watch<WorkoutProvider>();
    final minutes = workout.duration?.inMinutes ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.name),
        actions: [
          //TODO: 2. tombol ganti nama workout dari riwayat
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Rename workout',
            onPressed: () async {
              final newName = await showRenameDialog(context, workout.name);
              if (newName != null && context.mounted) {
                context
                    .read<WorkoutProvider>()
                    .renameHistoryWorkout(workout, newName);
              }
            },
          ),
          //TODO: 4. tombol hapus workout dari riwayat, konfirmasi dulu biar ga kepencet
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete workout',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Delete workout?'),
                  content: const Text('This workout will be removed from your history.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                context.read<WorkoutProvider>().deleteHistoryWorkout(workout);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.card,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Summary(label: 'Date', value: formatDate(workout.startedAt)),
                  _Summary(label: 'Duration', value: '$minutes min'),
                  _Summary(label: 'Sets', value: '${workout.totalSets}'),
                  _Summary(
                    label: 'Volume',
                    value: '${formatWeight(workout.totalVolume)} kg',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          //TODO: 3. daftar exercise + set-nya, nanti bisa ditambah tombol ulangi workout
          for (final exercise in workout.exercises)
            Card(
              color: AppColors.card,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < exercise.sets.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(width: 32, child: Text('${i + 1}')),
                            Expanded(
                              child: Text(
                                '${formatWeight(exercise.sets[i].weight)} kg × '
                                '${exercise.sets[i].reps}',
                              ),
                            ),
                            Icon(
                              exercise.sets[i].done
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final String label;
  final String value;

  const _Summary({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}