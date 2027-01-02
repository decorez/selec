import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dummy_exercises.dart';
import '../models/workout.dart';
import '../providers/favorite_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/exercise_tile.dart';
import '../widgets/workout_card.dart';
import 'favorite_screen.dart';
import 'history_screen.dart';
import 'workout_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteIds = context.watch<FavoriteProvider>().ids;
    final favorites =
        dummyExercises.where((e) => favoriteIds.contains(e.id)).toList();
    final workouts = context.watch<WorkoutProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Selec')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                //TODO: 1. streak diambil dari provider: hari berturut-turut yang ada workout selesai
                Expanded(
                  child: _StatCard(
                    label: 'Streak',
                    value:
                        '${workouts.streak} ${workouts.streak == 1 ? 'day' : 'days'}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Weekly volume',
                    value: '${formatWeight(workouts.weeklyVolume)} kg',
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: FilledButton.icon(
              onPressed: () {
                if (!workouts.hasActive) {
                  context.read<WorkoutProvider>().startWorkout();
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorkoutScreen()),
                );
              },
              icon: Icon(workouts.hasActive ? Icons.play_arrow : Icons.add),
              label: Text(
                workouts.hasActive ? 'Continue Workout' : 'Start Workout',
              ),
            ),
          ),
          //TODO: 2. tombol See all buat buka riwayat workout lengkap, cuma muncul kalau udah ada workout
          _SectionHeader(
            title: 'Recent workouts',
            actionLabel: workouts.history.isEmpty ? null : 'See all',
            onAction: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          if (workouts.history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('No workouts yet. Start your first one!'),
            )
          else
            for (final w in workouts.history.take(3)) WorkoutCard(workout: w),
          _SectionHeader(
            title: 'Favorites',
            actionLabel: 'See all',
            onAction: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoriteScreen()),
              );
            },
          ),
          if (favorites.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'No favorites yet. Tap the heart on an exercise to save it.',
              ),
            )
          else
            for (final e in favorites.take(3)) ExerciseTile(exercise: e),
          const _SectionHeader(title: 'Popular exercises'),
          for (final e in dummyExercises.take(3)) ExerciseTile(exercise: e),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}