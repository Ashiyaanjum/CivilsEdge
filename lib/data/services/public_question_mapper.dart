import '../models/question_record.dart';

/// Maps public records conservatively. Imported content is always pending review.
class PublicQuestionMapper {
  const PublicQuestionMapper();

  QuestionRecord? map(Map<String, dynamic> row) {
    final prompt = _first(row, ['question', 'questionText', 'prompt', 'stem', 'text']);
    final explanation = _first(row, ['explanation', 'solution', 'answerExplanation']);
    final rawOptions = row['options'] ?? row['choices'];
    if (prompt.isEmpty || explanation.isEmpty || rawOptions is! List) return null;
    final options = rawOptions.whereType<String>().toList();
    if (options.length < 2) return null;
    final rawAnswer = row['correctOption'] ?? row['correctAnswer'] ?? row['answer'];
    final answer = rawAnswer is int ? rawAnswer :
      options.indexWhere((option) => option.trim().toLowerCase() == rawAnswer?.toString().trim().toLowerCase());
    if (answer < 0 || answer >= options.length) return null;

    final explicitPyq = row['isAuthenticPyq'] == true ||
      row['sourceType']?.toString().toLowerCase() == 'authentic_pyq';
    final year = int.tryParse((row['year'] ?? row['examYear'] ?? '').toString());
    final paper = (row['paper'] ?? row['exam'] ?? '').toString();
    final reference = (row['sourceUrl'] ?? row['source_url'] ?? row['url'] ?? row['reference'] ?? '').toString();
    final isCompletePyq = explicitPyq && year != null && paper.isNotEmpty && reference.isNotEmpty;
    final rawId = row['id'] ?? row['_id'] ?? reference.hashCode;
    return QuestionRecord(
      id: 'public-$rawId',
      subject: (row['subject'] ?? 'Unclassified').toString(),
      topic: (row['topic'] ?? 'Unclassified').toString(),
      prompt: prompt, options: options, correctOption: answer,
      explanation: explanation,
      sourceType: isCompletePyq ? QuestionSourceType.authenticPyq : QuestionSourceType.internetResearch,
      difficulty: QuestionDifficulty.moderate,
      sourceTitle: (row['sourceTitle'] ?? row['source'] ?? 'Public educational question record').toString(),
      sourceReference: reference,
      examYear: isCompletePyq ? year : null,
      paper: isCompletePyq ? paper : '',
      reviewStatus: QuestionReviewStatus.pendingReview,
      reviewNote: 'Imported public record. Verify original wording, answer key and source before activating.',
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  String _first(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }
}
