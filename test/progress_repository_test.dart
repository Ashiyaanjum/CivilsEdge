import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upsc_quiz_master/data/services/progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads an empty progress summary as zero totals', () async {
    final repository = ProgressRepository();
    final result = await repository.load();

    expect(result.answered, 0);
    expect(result.correct, 0);
  });

  test('saves and restores progress across repository instances', () async {
    final repository = ProgressRepository();
    await repository.save(answered: 12, correct: 9);

    final restored = await ProgressRepository().load();

    expect(restored.answered, 12);
    expect(restored.correct, 9);
  });

  test('reset removes saved progress', () async {
    final repository = ProgressRepository();
    await repository.save(answered: 7, correct: 4);
    await repository.reset();

    final restored = await repository.load();

    expect(restored.answered, 0);
    expect(restored.correct, 0);
  });
}
