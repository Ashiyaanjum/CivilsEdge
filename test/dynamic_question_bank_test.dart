import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/data/models/question_record.dart';
import 'package:upsc_quiz_master/data/services/question_quality_validator.dart';
import 'package:upsc_quiz_master/data/services/question_selector.dart';

QuestionRecord question(String id,
        {QuestionReviewStatus status = QuestionReviewStatus.validated}) =>
    QuestionRecord(
      id: id,
      subject: 'Polity',
      topic: 'Parliament',
      prompt: 'Which constitutional feature is being tested in question $id?',
      options: const ['Option A', 'Option B', 'Option C', 'Option D'],
      correctOption: 1,
      explanation:
          'This explanation gives the reason for the correct constitutional answer.',
      sourceType: QuestionSourceType.curatedPractice,
      difficulty: QuestionDifficulty.moderate,
      sourceTitle: 'Editorially curated practice set',
      sourceReference: 'app://curated',
      reviewStatus: status,
    );

void main() {
  group('QuestionQualityValidator', () {
    const validator = QuestionQualityValidator();

    test('accepts a structurally complete curated question', () {
      expect(validator.validate(question('q1')), isEmpty);
    });

    test('rejects malformed answer options and missing source attribution', () {
      final invalid = QuestionRecord(
        id: 'bad',
        subject: 'Polity',
        topic: 'Parliament',
        prompt:
            'Which constitutional feature is being tested in this question?',
        options: const ['Same', 'Same', '', 'Other'],
        correctOption: 8,
        explanation: '',
        sourceType: QuestionSourceType.authenticPyq,
        difficulty: QuestionDifficulty.moderate,
        sourceTitle: '',
        sourceReference: '',
      );
      final issues = validator.validate(invalid);
      expect(issues,
          contains('Correct answer index is outside the option range.'));
      expect(issues.any((issue) => issue.contains('Duplicate answer options')),
          isTrue);
      expect(issues.any((issue) => issue.toLowerCase().contains('explanation')),
          isTrue);
      expect(issues.any((issue) => issue.contains('examination year')), isTrue);
    });
  });

  group('QuestionSelector', () {
    const selector = QuestionSelector();

    test('prioritises unseen questions and returns a randomised unique set',
        () {
      final pool = List.generate(12, (i) => question('q$i'));
      final result = selector.select(
        available: pool,
        attemptedIds: {'q0', 'q1', 'q2'},
        incorrectIds: {'q1'},
        count: 5,
        random: Random(4),
      );
      expect(result, hasLength(5));
      expect(result.map((q) => q.id).toSet(), hasLength(5));
      expect(result.any((q) => !{'q0', 'q1', 'q2'}.contains(q.id)), isTrue);
    });

    test(
        'does not invent or duplicate questions when fewer than requested exist',
        () {
      final pool = [question('one'), question('two'), question('three')];
      final result = selector.select(
        available: pool,
        attemptedIds: {},
        incorrectIds: {},
        count: 50,
        random: Random(2),
      );
      expect(result, hasLength(3));
      expect(result.map((q) => q.id).toSet(), hasLength(3));
    });

    test('revision can select previously incorrect questions again', () {
      final pool = [question('one'), question('two'), question('three')];
      final result = selector.select(
        available: pool,
        attemptedIds: {'one', 'two', 'three'},
        incorrectIds: {'two'},
        count: 10,
        random: Random(1),
      );
      expect(result.map((q) => q.id), contains('two'));
    });

    test('does not include unreviewed questions in active practice', () {
      final pool = [
        question('ready'),
        question('draft', status: QuestionReviewStatus.pendingReview)
      ];
      final result = selector.select(
        available: pool,
        attemptedIds: {},
        incorrectIds: {},
        count: 10,
        random: Random(3),
      );
      expect(result.map((q) => q.id), ['ready']);
    });
  });
}
