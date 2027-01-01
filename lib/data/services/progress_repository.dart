import 'package:shared_preferences/shared_preferences.dart';

/// Stores the small practice summary locally without creating a user account.
class ProgressRepository {
  static const _answeredKey = 'progress_answered_v1';
  static const _correctKey = 'progress_correct_v1';

  /// Reads the last saved totals. Invalid values safely fall back to zero.
  Future<({int answered, int correct})> load() async {
    final preferences = await SharedPreferences.getInstance();
    final answered = preferences.getInt(_answeredKey) ?? 0;
    final correct = preferences.getInt(_correctKey) ?? 0;
    return (
      answered: answered,
      correct: correct > answered ? answered : correct
    );
  }

  /// Persists the latest totals on the device.
  Future<void> save({required int answered, required int correct}) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_answeredKey, answered);
    await preferences.setInt(_correctKey, correct);
  }

  /// Clears the local summary when the user requests a reset.
  Future<void> reset() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_answeredKey);
    await preferences.remove(_correctKey);
  }
}
