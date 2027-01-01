import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/features/learning/domain/optional_subject.dart';
import 'package:upsc_quiz_master/features/learning/domain/optional_subject_catalogue.dart';

void main() {
  group('OptionalSubjectCatalogue', () {
    test('contains unique stable identifiers', () {
      final ids = OptionalSubjectCatalogue.all.map((item) => item.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids, isNotEmpty);
    });

    test('contains literature and non-literature choices', () {
      expect(
          OptionalSubjectCatalogue.all.any(
              (item) => item.category == OptionalSubjectCategory.literature),
          isTrue);
      expect(
          OptionalSubjectCatalogue.all.any(
              (item) => item.category == OptionalSubjectCategory.nonLiterature),
          isTrue);
    });

    test('returns Hindi labels for Hindi locale', () {
      final history = OptionalSubjectCatalogue.byId('history');
      expect(history, isNotNull);
      expect(history!.nameFor('hi'), 'इतिहास');
      expect(history.nameFor('en'), 'History');
    });

    test('search finds English and Hindi labels', () {
      expect(
          OptionalSubjectCatalogue.search('geography').single.id, 'geography');
      expect(OptionalSubjectCatalogue.search('इतिहास').single.id, 'history');
    });

    test('unknown subject id returns null', () {
      expect(OptionalSubjectCatalogue.byId('not-a-subject'), isNull);
    });

    test('empty search returns all entries without exposing mutable list', () {
      final result = OptionalSubjectCatalogue.search('');
      expect(result.length, OptionalSubjectCatalogue.all.length);
      expect(() => result.clear(), throwsUnsupportedError);
    });
  });
}
