import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/features/learning/domain/syllabus_node.dart';
import 'package:upsc_quiz_master/features/learning/domain/syllabus_taxonomy.dart';

void main() {
  group('SyllabusTaxonomy.createId', () {
    test('creates a deterministic hierarchical identifier', () {
      final id = SyllabusTaxonomy.createId(
        type: SyllabusNodeType.topic,
        parentId: 'upsc-cse/gs-paper-1',
        name: 'Indian Polity & Governance',
      );
      expect(id, 'topic/upsc-cse-gs-paper-1/indian-polity-governance');
    });

    test('rejects a name that cannot produce a stable slug', () {
      expect(
        () => SyllabusTaxonomy.createId(
          type: SyllabusNodeType.topic,
          parentId: 'paper-1',
          name: '---',
        ),
        throwsArgumentError,
      );
    });
  });

  group('SyllabusTaxonomy.validate', () {
    const validTree = [
      SyllabusNode(
        id: 'upsc-cse',
        type: SyllabusNodeType.exam,
        name: 'UPSC Civil Services Examination',
        examTrack: 'upsc-cse',
      ),
      SyllabusNode(
        id: 'upsc-cse-gs1',
        type: SyllabusNodeType.paper,
        name: 'General Studies Paper I',
        examTrack: 'upsc-cse',
        parentId: 'upsc-cse',
        paperCode: 'GS-I',
        sourceReference: 'https://upsc.gov.in/',
      ),
      SyllabusNode(
        id: 'upsc-cse-gs1-history',
        type: SyllabusNodeType.subject,
        name: 'History',
        examTrack: 'upsc-cse',
        parentId: 'upsc-cse-gs1',
      ),
      SyllabusNode(
        id: 'upsc-cse-gs1-history-modern',
        type: SyllabusNodeType.topic,
        name: 'Modern India',
        examTrack: 'upsc-cse',
        parentId: 'upsc-cse-gs1-history',
      ),
      SyllabusNode(
        id: 'upsc-cse-gs1-history-modern-revolt',
        type: SyllabusNodeType.subtopic,
        name: 'Revolt of 1857',
        examTrack: 'upsc-cse',
        parentId: 'upsc-cse-gs1-history-modern',
      ),
    ];

    test('accepts a complete hierarchy', () {
      expect(SyllabusTaxonomy.validate(validTree), isEmpty);
    });

    test('reports duplicate IDs, missing parents and invalid hierarchy', () {
      const invalid = [
        SyllabusNode(
          id: 'exam',
          type: SyllabusNodeType.exam,
          name: 'Exam',
          examTrack: 'track-a',
        ),
        SyllabusNode(
          id: 'exam',
          type: SyllabusNodeType.paper,
          name: 'Paper',
          examTrack: 'track-a',
          parentId: 'missing',
        ),
        SyllabusNode(
          id: 'orphan',
          type: SyllabusNodeType.topic,
          name: 'Topic',
          examTrack: 'track-b',
          parentId: 'exam',
        ),
      ];
      final issues = SyllabusTaxonomy.validate(invalid);
      expect(issues.any((issue) => issue.contains('Duplicate')), isTrue);
      expect(issues.any((issue) => issue.contains('Missing parent')), isTrue);
      expect(issues.any((issue) => issue.contains('Invalid parent type')), isTrue);
    });
  });

  group('TopicQuestionCoverage', () {
    test('reports the remaining number without inventing questions', () {
      const coverage = TopicQuestionCoverage(
        topicId: 'upsc-cse-gs1-history-modern',
        validatedQuestionCount: 32,
      );
      expect(coverage.remaining, 18);
      expect(coverage.targetMet, isFalse);
      expect(coverage.completionRatio, closeTo(.64, .0001));
    });

    test('caps completion at 100 percent once the target is met', () {
      const coverage = TopicQuestionCoverage(
        topicId: 'topic-a',
        validatedQuestionCount: 63,
      );
      expect(coverage.remaining, 0);
      expect(coverage.targetMet, isTrue);
      expect(coverage.completionRatio, 1);
    });
  });
}
