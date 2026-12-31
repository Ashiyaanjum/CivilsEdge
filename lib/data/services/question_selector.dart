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
    final pool = available.where((q) => q.isReadyForPractice &&
      (subject == null || q.subject == subject) &&
      (topic == null || q.topic == topic)).toList();
    if (pool.isEmpty) return const [];
    final unseen = pool.where((q) => !attemptedIds.contains(q.id)).toList();
    final incorrect = pool.where((q) => incorrectIds.contains(q.id)).toList();
    final result = <QuestionRecord>[];
    final used = <String>{};
    void add(List<QuestionRecord> source) {
      source.shuffle(rng);
      for (final q in source) {
        if (result.length >= count) break;
        if (used.add(q.id)) result.add(q);
      }
    }
    add(unseen);
    if (result.length < count) add(incorrect);
    if (result.length < count) add(pool);
    while (result.length < count) {
      result.add(pool[rng.nextInt(pool.length)]);
    }
    result.shuffle(rng);
    return result;
  }
}
