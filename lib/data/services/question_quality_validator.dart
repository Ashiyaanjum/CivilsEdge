import '../models/question_record.dart';

/// Deterministic structural validation. This is not a substitute for factual
/// verification against cited primary sources or human review.
class QuestionQualityValidator {
  const QuestionQualityValidator();

  List<String> validate(QuestionRecord question) {
    final issues = <String>[];
    if (question.id.trim().isEmpty) issues.add('Missing stable question ID.');
    if (question.subject.trim().isEmpty) issues.add('Missing subject.');
    if (question.topic.trim().isEmpty) issues.add('Missing topic.');
    if (question.prompt.trim().length < 20)
      issues.add('Question wording is too short.');
    if (question.explanation.trim().length < 20)
      issues.add('Explanation is missing or too short.');
    if (question.options.length < 2)
      issues.add('At least two answer options are required.');
    if (question.correctOption < 0 ||
        question.correctOption >= question.options.length) {
      issues.add('Correct answer index is outside the option range.');
    }
    final options = question.options.map(_normalise).toList();
    if (options.any((option) => option.isEmpty))
      issues.add('An answer option is empty.');
    if (options.toSet().length != options.length)
      issues.add('Duplicate answer options detected.');
    if (question.sourceTitle.trim().isEmpty)
      issues.add('Source attribution is missing.');
    if (question.sourceType == QuestionSourceType.authenticPyq) {
      if (question.examYear == null)
        issues.add('Authentic PYQ requires an examination year.');
      if (question.paper.trim().isEmpty)
        issues.add('Authentic PYQ requires a paper reference.');
      if (question.sourceReference.trim().isEmpty)
        issues.add('Authentic PYQ requires an original source reference.');
    }
    if (question.sourceType != QuestionSourceType.curatedPractice &&
        question.sourceReference.trim().isEmpty) {
      issues.add('A source reference or evidence context is required.');
    }
    return issues;
  }

  String normalisePrompt(String value) => _normalise(value);
  String _normalise(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}
