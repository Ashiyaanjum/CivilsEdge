/// A configurable UPSC Mains optional subject entry.
class OptionalSubject {
  const OptionalSubject({
    required this.id,
    required this.englishName,
    required this.hindiName,
    required this.category,
  });

  final String id;
  final String englishName;
  final String hindiName;
  final OptionalSubjectCategory category;

  String nameFor(String languageCode) =>
      languageCode.toLowerCase().startsWith('hi') ? hindiName : englishName;
}

enum OptionalSubjectCategory { nonLiterature, literature }
