
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:selec/repositories/exercise_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('Verify SQLite exercise count', () async {
    final repository = ExerciseRepository();

    await repository.seedExercises();

    final count = await repository.getExerciseCount();

    expect(count, 8);
  });
}
