import 'quiz_question.dart';
import 'question_record.dart';

/// Converts original in-app questions to stable database rows.
/// This set is curated practice, never labelled as authentic UPSC PYQs.
List<QuestionRecord> buildStarterQuestionRecords() {
  final now = DateTime.now().millisecondsSinceEpoch;
  return List.generate(starterQuestions.length, (index) {
    final q = starterQuestions[index];
    return QuestionRecord(
      id: 'curated-starter-\${index + 1}',
      subject: q.subject,
      topic: q.topic,
      prompt: q.prompt,
      options: q.options,
      correctOption: q.answer,
      explanation: q.explanation,
      sourceType: QuestionSourceType.curatedPractice,
      difficulty: QuestionDifficulty.easy,
      sourceTitle: 'UPSC Quiz Master editorial starter set',
      sourceReference: 'app://curated-starter-set/v1',
      reviewStatus: QuestionReviewStatus.validated,
      createdAt: now,
      updatedAt: now,
    );
  });
}
