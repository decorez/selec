import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/favorite_provider.dart';
import 'providers/workout_provider.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final favorites = FavoriteProvider();
  final workouts = WorkoutProvider();
  await favorites.load();
  await workouts.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: workouts),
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