import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/data/models/question_record.dart';
import 'package:upsc_quiz_master/data/services/public_question_mapper.dart';

void main() {
  const mapper = PublicQuestionMapper();

  Map<String, dynamic> publicRecord({required String sourceUrl}) => {
        'id': 'record-1',
        'question':
            'Which constitutional article provides the right to constitutional remedies?',
        'options': ['Article 14', 'Article 19', 'Article 21', 'Article 32'],
        'answer': 3,
        'explanation':
            'Article 32 enables a person to move the Supreme Court for enforcement of Fundamental Rights.',
        'subject': 'Polity',
        'topic': 'Fundamental Rights',
        'isAuthenticPyq': true,
        'year': 2024,
        'paper': 'General Studies Paper I',
        'sourceUrl': sourceUrl,
        'sourceTitle': 'Previous examination paper',
      };

  test('only explicit records with official paper references can be tagged PYQ',
      () {
    final official = mapper
        .map(publicRecord(sourceUrl: 'https://upsc.gov.in/exams/paper.pdf'));
    final thirdParty = mapper
        .map(publicRecord(sourceUrl: 'https://example.com/copied-paper.pdf'));
    expect(official?.sourceType, QuestionSourceType.authenticPyq);
    expect(official?.reviewStatus, QuestionReviewStatus.pendingReview);
    expect(thirdParty?.sourceType, QuestionSourceType.internetResearch);
  });

  test('public question without answer or explanation is not imported', () {
    final incomplete = publicRecord(sourceUrl: 'https://upsc.gov.in/paper.pdf')
      ..remove('explanation');
    expect(mapper.map(incomplete), isNull);
  });
}
