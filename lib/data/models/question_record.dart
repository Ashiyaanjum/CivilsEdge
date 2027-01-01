import 'dart:convert';

/// Provenance categories required by the dynamic question bank.
enum QuestionSourceType {
  uploadedNotes,
  aiGenerated,
  internetResearch,
  authenticPyq,
  curatedPractice
}

enum QuestionDifficulty { easy, moderate, difficult }

enum QuestionFormat {
  singleCorrect,
  statementBased,
  analytical,
  applicationBased,
  assertionReason,
  matchFollowing,
  chronology,
  mapBased,
  caseBased
}

enum QuestionReviewStatus { pendingReview, validated, flagged, rejected }

/// A question with explicit provenance, validation and UPSC metadata.
class QuestionRecord {
  const QuestionRecord({
    required this.id,
    required this.subject,
    required this.topic,
    this.subtopic = '',
    required this.prompt,
    required this.options,
    required this.correctOption,
    required this.explanation,
    required this.sourceType,
    required this.difficulty,
    this.format = QuestionFormat.singleCorrect,
    this.sourceTitle = '',
    this.sourceReference = '',
    this.examYear,
    this.paper = '',
    this.sourceDate,
    this.reviewStatus = QuestionReviewStatus.pendingReview,
    this.reviewNote = '',
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  final String id, subject, topic, subtopic, prompt, explanation;
  final List<String> options;
  final int correctOption;
  final QuestionSourceType sourceType;
  final QuestionDifficulty difficulty;
  final QuestionFormat format;
  final String sourceTitle, sourceReference, paper, reviewNote;
  final int? examYear;
  final String? sourceDate;
  final QuestionReviewStatus reviewStatus;
  final int createdAt, updatedAt;

  bool get isAuthenticPyq => sourceType == QuestionSourceType.authenticPyq;
  bool get isReadyForPractice => reviewStatus == QuestionReviewStatus.validated;

  Map<String, Object?> toMap() => {
        'id': id,
        'subject': subject,
        'topic': topic,
        'subtopic': subtopic,
        'prompt': prompt,
        'options_json': jsonEncode(options),
        'correct_option': correctOption,
        'explanation': explanation,
        'source_type': sourceType.name,
        'difficulty': difficulty.name,
        'format': format.name,
        'source_title': sourceTitle,
        'source_reference': sourceReference,
        'exam_year': examYear,
        'paper': paper,
        'source_date': sourceDate,
        'review_status': reviewStatus.name,
        'review_note': reviewNote,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory QuestionRecord.fromMap(Map<String, Object?> map) {
    T enumValue<T extends Enum>(List<T> values, Object? value, T fallback) {
      for (final item in values) {
        if (item.name == value) return item;
      }
      return fallback;
    }

    return QuestionRecord(
      id: map['id'] as String,
      subject: map['subject'] as String,
      topic: map['topic'] as String,
      subtopic: map['subtopic'] as String? ?? '',
      prompt: map['prompt'] as String,
      options: (jsonDecode(map['options_json'] as String) as List)
          .whereType<String>()
          .toList(),
      correctOption: map['correct_option'] as int,
      explanation: map['explanation'] as String,
      sourceType: enumValue(QuestionSourceType.values, map['source_type'],
          QuestionSourceType.curatedPractice),
      difficulty: enumValue(QuestionDifficulty.values, map['difficulty'],
          QuestionDifficulty.moderate),
      format: enumValue(
          QuestionFormat.values, map['format'], QuestionFormat.singleCorrect),
      sourceTitle: map['source_title'] as String? ?? '',
      sourceReference: map['source_reference'] as String? ?? '',
      examYear: map['exam_year'] as int?,
      paper: map['paper'] as String? ?? '',
      sourceDate: map['source_date'] as String?,
      reviewStatus: enumValue(QuestionReviewStatus.values, map['review_status'],
          QuestionReviewStatus.pendingReview),
      reviewNote: map['review_note'] as String? ?? '',
      createdAt: map['created_at'] as int? ?? 0,
      updatedAt: map['updated_at'] as int? ?? 0,
    );
  }
}
