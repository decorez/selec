import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/workout_provider.dart';
import '../widgets/workout_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //TODO: 1. ambil semua workout yang udah selesai, yang terbaru ada di atas
    final history = context.watch<WorkoutProvider>().history;

    return Scaffold(
      appBar: AppBar(title: const Text('Workout history')),
      //TODO: 2. kalau belum ada workout tampilin pesan kosong, kalau ada tampilin daftarnya
      body: history.isEmpty
          ? const Center(child: Text('No workouts yet.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: history.length,
              itemBuilder: (_, i) => WorkoutCard(workout: history[i]),
            ),
    );
  }
}