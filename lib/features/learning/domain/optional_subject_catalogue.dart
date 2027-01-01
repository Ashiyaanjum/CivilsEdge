import 'optional_subject.dart';

/// Catalogue of optional-subject choices supported by the UPSC CSE framework.
///
/// This is a choice catalogue, not a claim that syllabus content or PYQs for
/// every subject have already been supplied and editorially validated.
abstract final class OptionalSubjectCatalogue {
  static const List<OptionalSubject> all = [
    OptionalSubject(
        id: 'agriculture',
        englishName: 'Agriculture',
        hindiName: 'कृषि',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'animal_husbandry_veterinary_science',
        englishName: 'Animal Husbandry and Veterinary Science',
        hindiName: 'पशुपालन एवं पशु चिकित्सा विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'anthropology',
        englishName: 'Anthropology',
        hindiName: 'मानव विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'botany',
        englishName: 'Botany',
        hindiName: 'वनस्पति विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'chemistry',
        englishName: 'Chemistry',
        hindiName: 'रसायन विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'civil_engineering',
        englishName: 'Civil Engineering',
        hindiName: 'सिविल इंजीनियरिंग',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'commerce_accountancy',
        englishName: 'Commerce and Accountancy',
        hindiName: 'वाणिज्य एवं लेखांकन',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'economics',
        englishName: 'Economics',
        hindiName: 'अर्थशास्त्र',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'electrical_engineering',
        englishName: 'Electrical Engineering',
        hindiName: 'विद्युत इंजीनियरिंग',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'geography',
        englishName: 'Geography',
        hindiName: 'भूगोल',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'geology',
        englishName: 'Geology',
        hindiName: 'भूविज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'history',
        englishName: 'History',
        hindiName: 'इतिहास',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'law',
        englishName: 'Law',
        hindiName: 'विधि',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'management',
        englishName: 'Management',
        hindiName: 'प्रबंधन',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'mathematics',
        englishName: 'Mathematics',
        hindiName: 'गणित',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'mechanical_engineering',
        englishName: 'Mechanical Engineering',
        hindiName: 'यांत्रिक इंजीनियरिंग',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'medical_science',
        englishName: 'Medical Science',
        hindiName: 'चिकित्सा विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'philosophy',
        englishName: 'Philosophy',
        hindiName: 'दर्शनशास्त्र',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'physics',
        englishName: 'Physics',
        hindiName: 'भौतिक विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'political_science_international_relations',
        englishName: 'Political Science and International Relations',
        hindiName: 'राजनीति विज्ञान एवं अंतरराष्ट्रीय संबंध',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'psychology',
        englishName: 'Psychology',
        hindiName: 'मनोविज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'public_administration',
        englishName: 'Public Administration',
        hindiName: 'लोक प्रशासन',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'sociology',
        englishName: 'Sociology',
        hindiName: 'समाजशास्त्र',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'statistics',
        englishName: 'Statistics',
        hindiName: 'सांख्यिकी',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'zoology',
        englishName: 'Zoology',
        hindiName: 'प्राणी विज्ञान',
        category: OptionalSubjectCategory.nonLiterature),
    OptionalSubject(
        id: 'literature_assamese',
        englishName: 'Literature — Assamese',
        hindiName: 'साहित्य — असमिया',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_bengali',
        englishName: 'Literature — Bengali',
        hindiName: 'साहित्य — बांग्ला',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_bodo',
        englishName: 'Literature — Bodo',
        hindiName: 'साहित्य — बोडो',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_dogri',
        englishName: 'Literature — Dogri',
        hindiName: 'साहित्य — डोगरी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_english',
        englishName: 'Literature — English',
        hindiName: 'साहित्य — अंग्रेज़ी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_gujarati',
        englishName: 'Literature — Gujarati',
        hindiName: 'साहित्य — गुजराती',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_hindi',
        englishName: 'Literature — Hindi',
        hindiName: 'साहित्य — हिंदी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_kannada',
        englishName: 'Literature — Kannada',
        hindiName: 'साहित्य — कन्नड़',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_kashmiri',
        englishName: 'Literature — Kashmiri',
        hindiName: 'साहित्य — कश्मीरी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_konkani',
        englishName: 'Literature — Konkani',
        hindiName: 'साहित्य — कोंकणी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_maithili',
        englishName: 'Literature — Maithili',
        hindiName: 'साहित्य — मैथिली',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_malayalam',
        englishName: 'Literature — Malayalam',
        hindiName: 'साहित्य — मलयालम',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_manipuri',
        englishName: 'Literature — Manipuri',
        hindiName: 'साहित्य — मणिपुरी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_marathi',
        englishName: 'Literature — Marathi',
        hindiName: 'साहित्य — मराठी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_nepali',
        englishName: 'Literature — Nepali',
        hindiName: 'साहित्य — नेपाली',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_odia',
        englishName: 'Literature — Odia',
        hindiName: 'साहित्य — ओड़िया',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_punjabi',
        englishName: 'Literature — Punjabi',
        hindiName: 'साहित्य — पंजाबी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_sanskrit',
        englishName: 'Literature — Sanskrit',
        hindiName: 'साहित्य — संस्कृत',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_santhali',
        englishName: 'Literature — Santhali',
        hindiName: 'साहित्य — संताली',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_sindhi',
        englishName: 'Literature — Sindhi',
        hindiName: 'साहित्य — सिंधी',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_tamil',
        englishName: 'Literature — Tamil',
        hindiName: 'साहित्य — तमिल',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_telugu',
        englishName: 'Literature — Telugu',
        hindiName: 'साहित्य — तेलुगु',
        category: OptionalSubjectCategory.literature),
    OptionalSubject(
        id: 'literature_urdu',
        englishName: 'Literature — Urdu',
        hindiName: 'साहित्य — उर्दू',
        category: OptionalSubjectCategory.literature),
  ];

  static List<OptionalSubject> search(String query,
      {String languageCode = 'en'}) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return List.unmodifiable(all);
    return List.unmodifiable(all.where(
      (subject) =>
          subject.englishName.toLowerCase().contains(term) ||
          subject.hindiName.contains(query.trim()) ||
          subject.id.contains(term) ||
          subject.nameFor(languageCode).toLowerCase().contains(term),
    ));
  }

  static OptionalSubject? byId(String id) {
    for (final subject in all) {
      if (subject.id == id) return subject;
    }
    return null;
  }
}
