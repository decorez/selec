import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../screens/workout_detail_screen.dart';
import '../theme/app_theme.dart';

//TODO: 1. kartu ringkasan satu workout, dipake di Home (Recent workouts) dan layar riwayat lengkap
class WorkoutCard extends StatelessWidget {
  final Workout workout;

  const WorkoutCard({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    final minutes = workout.duration?.inMinutes ?? 0;
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        title: Text(workout.name),
        subtitle: Text(
          '${formatDate(workout.startedAt)} • $minutes min\n'
          '${workout.exercises.length} exercises • ${workout.totalSets} sets • '
          '${formatWeight(workout.totalVolume)} kg',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        //TODO: 2. ketuk kartu buat buka detail workout
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorkoutDetailScreen(workout: workout),
            ),
          );
        },
      ),
    );
  }
}