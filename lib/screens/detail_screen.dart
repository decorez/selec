import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../providers/favorite_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

class DetailScreen extends StatelessWidget {
  final Exercise exercise;

  const DetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>();
    final isFav = favorites.isFavorite(exercise.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () =>
                context.read<FavoriteProvider>().toggle(exercise.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.cardHighlight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Icon(Icons.fitness_center, size: 64)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(exercise.muscleGroup)),
              Chip(label: Text(exercise.equipment)),
            ],
          ),
          const SizedBox(height: 16),
          Text('Instructions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(exercise.instructions),
          const SizedBox(height: 24),
          Text('History & PR', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          //TODO: 1. riwayat dan rekor pribadi exercise ini, datanya dari workout yang udah selesai
          _HistorySection(exerciseId: exercise.id),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              context.read<WorkoutProvider>().addExercise(exercise);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to workout')),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add to workout'),
          ),
        ],
      ),
    );
  }
}

class _HistorySection extends StatelessWidget {
  final String exerciseId;

  const _HistorySection({required this.exerciseId});

  @override
  Widget build(BuildContext context) {
    //TODO: 2. watch provider biar otomatis update kalau ada workout baru selesai
    final workouts = context.watch<WorkoutProvider>();
    final logs = workouts.logsFor(exerciseId);
    final best = workouts.bestSetFor(exerciseId);

    if (logs.isEmpty || best == null) {
      return const Text('No workout history for this exercise yet.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //TODO: 3. kartu rekor pribadi (PR): beban terberat yang pernah diangkat
        Card(
          color: AppColors.card,
          child: ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text('Personal record'),
            subtitle: Text('${formatWeight(best.weight)} kg × ${best.reps}'),
          ),
        ),
        const SizedBox(height: 8),
        //TODO: 4. tampilin 5 sesi terakhir, tiap sesi ada daftar set-nya
        for (final log in logs.take(5))
          Card(
            color: AppColors.card,
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDate(log.date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  for (var i = 0; i < log.sets.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        'Set ${i + 1}: ${formatWeight(log.sets[i].weight)} kg × '
                        '${log.sets[i].reps}',
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}