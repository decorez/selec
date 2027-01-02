import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../theme/app_theme.dart';

// TODO: 1. tambah button hapus dari riwayat workout
// TODO: 2. tambah button untuk start workout dari riwayat workout

class WorkoutDetailScreen extends StatelessWidget {
  final Workout workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    final minutes = workout.duration?.inMinutes ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(workout.name)),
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