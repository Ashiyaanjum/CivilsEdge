import 'dart:math';
import '../models/question_record.dart';

/// Prioritises unseen questions, then incorrect questions, without banning
/// revision. If the pool is smaller than the requested quiz, items can repeat.
class QuestionSelector {
  const QuestionSelector();

  List<QuestionRecord> select({
    required List<QuestionRecord> available,
    required Set<String> attemptedIds,
    required Set<String> incorrectIds,
    required int count,
    Random? random,
    String? subject,
    String? topic,
  }) {
    if (count <= 0) return const [];
    final rng = random ?? Random();
    final pool = available
        .where((q) =>
            q.isReadyForPractice &&
            (subject == null || q.subject == subject) &&
            (topic == null || q.topic == topic))
        .toList();
    if (pool.isEmpty) return const [];
    final unseen = pool.where((q) => !attemptedIds.contains(q.id)).toList();
    final incorrect = pool.where((q) => incorrectIds.contains(q.id)).toList();
    final result = <QuestionRecord>[];
    final used = <String>{};
    void addBalanced(List<QuestionRecord> source) {
      final buckets = <QuestionDifficulty, List<QuestionRecord>>{
        for (final difficulty in QuestionDifficulty.values)
          difficulty: (source.where((q) => q.difficulty == difficulty).toList()
            ..shuffle(rng)),
      };
      // A round-robin order avoids a quiz being dominated by one difficulty
      // when the pool has enough variety. Missing levels are simply skipped.
      const order = [
        QuestionDifficulty.moderate,
        QuestionDifficulty.easy,
        QuestionDifficulty.difficult,
      ];
      var madeProgress = true;
      while (result.length < count && madeProgress) {
        madeProgress = false;
        for (final difficulty in order) {
          final bucket = buckets[difficulty]!;
          while (bucket.isNotEmpty && used.contains(bucket.first.id)) {
            bucket.removeAt(0);
          }
          if (bucket.isEmpty || result.length >= count) continue;
          final next = bucket.removeAt(0);
          if (used.add(next.id)) {
            result.add(next);
            madeProgress = true;
          }
        }
      }
    }

    addBalanced(unseen);
    if (result.length < count) addBalanced(incorrect);
    if (result.length < count) addBalanced(pool);
    // Never pad a quiz with duplicates. The caller displays the real pool size.
    result.shuffle(rng);
    return result;
  }
}
