import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/features/practice/domain/prelims_exam_policy.dart';

void main() {
  group('UPSC Prelims GS Paper I policy', () {
    const policy = PrelimsExamPolicy.generalStudiesI;

    test('uses the paper blueprint and marking scheme', () {
      expect(policy.questionCount, 100);
      expect(policy.maximumMarks, 200);
      expect(policy.duration, const Duration(minutes: 120));
      expect(policy.marksPerCorrect, 2);
      expect(policy.negativeMarksPerWrong, closeTo(2 / 3, 0.000001));
      expect(policy.qualifyingPercentage, isNull);
    });

    test('deducts one-third of marks assigned to a question for a wrong answer',
        () {
      final score = policy.score(correct: 60, wrong: 30, unanswered: 10);
      expect(score.positiveMarks, 120);
      expect(score.penaltyMarks, closeTo(20, 0.000001));
      expect(score.score, closeTo(100, 0.000001));
      expect(score.unanswered, 10);
    });
  });

  group('UPSC Prelims CSAT Paper II policy', () {
    const policy = PrelimsExamPolicy.csat;

    test('uses the qualifying paper blueprint and marking scheme', () {
      expect(policy.questionCount, 80);
      expect(policy.maximumMarks, 200);
      expect(policy.duration, const Duration(minutes: 120));
      expect(policy.marksPerCorrect, 2.5);
      expect(policy.negativeMarksPerWrong, closeTo(5 / 6, 0.000001));
      expect(policy.qualifyingMarks, 66);
    });

    test('determines the 33 percent qualifying threshold', () {
      final pass = policy.score(correct: 27, wrong: 0, unanswered: 53);
      final fail = policy.score(correct: 26, wrong: 0, unanswered: 54);
      expect(pass.score, 67.5);
      expect(pass.qualified, isTrue);
      expect(fail.score, 65);
      expect(fail.qualified, isFalse);
    });
  });

  test('rejects impossible totals and negative counts', () {
    expect(
      () =>
          PrelimsExamPolicy.csat.score(correct: 10, wrong: 10, unanswered: 10),
      throwsArgumentError,
    );
    expect(
      () => PrelimsExamPolicy.generalStudiesI
          .score(correct: -1, wrong: 0, unanswered: 101),
      throwsArgumentError,
    );
  });
}
