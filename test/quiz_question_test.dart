import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/data/models/quiz_question.dart';

void main() {
  test('offline practice bank contains valid multiple-choice questions', () {
    expect(starterQuestions.length, greaterThanOrEqualTo(20));

    for (final question in starterQuestions) {
      expect(question.subject, isNotEmpty);
      expect(question.topic, isNotEmpty);
      expect(question.prompt, isNotEmpty);
      expect(question.explanation, isNotEmpty);
      expect(question.options, hasLength(4));
      expect(question.answer, inInclusiveRange(0, question.options.length - 1));
      expect(question.options.toSet(), hasLength(question.options.length));
    }
  });

  test('offline practice bank covers the core prelims subjects', () {
    final subjects =
        starterQuestions.map((question) => question.subject).toSet();

    expect(
        subjects,
        containsAll([
          'Indian Polity',
          'Modern History',
          'Geography',
          'Economy',
          'Environment',
          'Science and Technology',
        ]));
  });
}
