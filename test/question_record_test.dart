import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/data/models/question_record.dart';

void main() {
  test(
      'question record preserves provenance and options through database mapping',
      () {
    const original = QuestionRecord(
      id: 'pyq-2024-001',
      subject: 'Polity',
      topic: 'Parliament',
      subtopic: 'Legislative procedure',
      prompt: 'Which statement about the legislative process is correct?',
      options: [
        'Option A',
        'Option B with a comma, and detail',
        'Option C',
        'Option D'
      ],
      correctOption: 1,
      explanation:
          'The cited official answer key identifies option B as correct.',
      sourceType: QuestionSourceType.authenticPyq,
      difficulty: QuestionDifficulty.difficult,
      format: QuestionFormat.statementBased,
      sourceTitle: 'UPSC Civil Services Preliminary Examination 2024',
      sourceReference: 'https://upsc.gov.in/example-paper',
      examYear: 2024,
      paper: 'General Studies Paper I',
      sourceDate: '2024-05-26',
      reviewStatus: QuestionReviewStatus.validated,
      reviewNote: 'Checked against official answer key.',
      createdAt: 100,
      updatedAt: 200,
    );
    final restored = QuestionRecord.fromMap(original.toMap());
    expect(restored.id, original.id);
    expect(restored.options, original.options);
    expect(restored.correctOption, 1);
    expect(restored.sourceType, QuestionSourceType.authenticPyq);
    expect(restored.examYear, 2024);
    expect(restored.paper, 'General Studies Paper I');
    expect(restored.sourceDate, '2024-05-26');
    expect(restored.isAuthenticPyq, isTrue);
    expect(restored.isReadyForPractice, isTrue);
  });
}
