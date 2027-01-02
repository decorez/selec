import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/favorite_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/workout_provider.dart';
import 'repositories/exercise_repository.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //TODO: 1. isi tabel exercises dulu, harus sebelum favorites.load() karena favorit butuh datanya (foreign key)
  final exerciseRepository = ExerciseRepository();
  await exerciseRepository.seedExercises();

  //TODO: 2. muat semua data yang tersimpan sebelum aplikasi jalan
  final favorites = FavoriteProvider();
  final workouts = WorkoutProvider();
  final profile = ProfileProvider();
  await favorites.load();
  await workouts.load();
  await profile.load();

  //TODO: 3. daftarin semua provider biar bisa dipake di semua screen
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: workouts),
        ChangeNotifierProvider.value(value: profile),
      ],
      child: const SelecApp(),
    ),
  );
}

class SelecApp extends StatelessWidget {
  const SelecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Selec',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainShell(),
    );
  }
}