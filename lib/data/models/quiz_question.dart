/// A single multiple-choice question used by the offline practice experience.
class QuizQuestion {
  const QuizQuestion({
    required this.subject,
    required this.topic,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  final String subject;
  final String topic;
  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;
}

/// Offline starter questions available without a network connection.
///
/// These are original practice questions, not represented as authentic UPSC PYQs.
const starterQuestions = <QuizQuestion>[
  QuizQuestion(
    subject: 'Indian Polity',
    topic: 'Fundamental Rights',
    prompt:
        'Which Part of the Constitution of India deals with Fundamental Rights?',
    options: ['Part II', 'Part III', 'Part IV', 'Part IVA'],
    answer: 1,
    explanation: 'Part III (Articles 12–35) contains the Fundamental Rights.',
  ),
  QuizQuestion(
    subject: 'Indian Polity',
    topic: 'Directive Principles',
    prompt:
        'The Directive Principles of State Policy are contained in which Part?',
    options: ['Part III', 'Part IV', 'Part V', 'Part IVA'],
    answer: 1,
    explanation:
        'Part IV of the Constitution contains the Directive Principles of State Policy.',
  ),
  QuizQuestion(
    subject: 'Indian Polity',
    topic: 'Constitutional Remedies',
    prompt:
        'Which Article provides the right to move the Supreme Court for enforcement of Fundamental Rights?',
    options: ['Article 14', 'Article 19', 'Article 21', 'Article 32'],
    answer: 3,
    explanation:
        'Article 32 guarantees the right to constitutional remedies before the Supreme Court.',
  ),
  QuizQuestion(
    subject: 'Indian Polity',
    topic: 'Parliament',
    prompt: 'Which House of Parliament is directly elected by the people?',
    options: ['Rajya Sabha', 'Lok Sabha', 'Both Houses', 'Neither House'],
    answer: 1,
    explanation:
        'Members of the Lok Sabha are directly elected by eligible voters.',
  ),
  QuizQuestion(
    subject: 'Indian Polity',
    topic: 'Constitutional Amendments',
    prompt:
        'Which amendment introduced the words “Socialist” and “Secular” into the Preamble?',
    options: [
      '24th Amendment',
      '42nd Amendment',
      '44th Amendment',
      '52nd Amendment'
    ],
    answer: 1,
    explanation:
        'The 42nd Constitutional Amendment Act, 1976 added “Socialist” and “Secular” to the Preamble.',
  ),
  QuizQuestion(
    subject: 'Modern History',
    topic: 'National Movement',
    prompt: 'The Indian National Congress was founded in which year?',
    options: ['1885', '1887', '1905', '1911'],
    answer: 0,
    explanation: 'The Indian National Congress was founded in 1885.',
  ),
  QuizQuestion(
    subject: 'Modern History',
    topic: 'National Movement',
    prompt:
        'The Dandi March of 1930 was associated with protest against which tax?',
    options: [
      'Land revenue',
      'Salt tax',
      'Income tax',
      'Customs duty on cotton'
    ],
    answer: 1,
    explanation:
        'Mahatma Gandhi led the Salt March to challenge the British salt laws.',
  ),
  QuizQuestion(
    subject: 'Modern History',
    topic: 'National Movement',
    prompt: 'The Quit India Movement was launched in which year?',
    options: ['1930', '1935', '1942', '1946'],
    answer: 2,
    explanation: 'The Quit India Movement was launched in August 1942.',
  ),
  QuizQuestion(
    subject: 'Modern History',
    topic: 'National Movement',
    prompt:
        'At which Congress session was the resolution for Purna Swaraj adopted?',
    options: [
      'Calcutta, 1906',
      'Lahore, 1929',
      'Karachi, 1931',
      'Lucknow, 1916'
    ],
    answer: 1,
    explanation:
        'The Lahore session of the Congress in December 1929 adopted the Purna Swaraj resolution.',
  ),
  QuizQuestion(
    subject: 'Modern History',
    topic: 'Colonial Policies',
    prompt: 'The Permanent Settlement in Bengal was introduced by:',
    options: [
      'Lord Wellesley',
      'Lord Cornwallis',
      'Lord Dalhousie',
      'Warren Hastings'
    ],
    answer: 1,
    explanation: 'Lord Cornwallis introduced the Permanent Settlement in 1793.',
  ),
  QuizQuestion(
    subject: 'Geography',
    topic: 'Physical Geography',
    prompt: 'Which is the longest river that flows entirely within India?',
    options: ['Ganga', 'Godavari', 'Narmada', 'Krishna'],
    answer: 1,
    explanation:
        'The Godavari is commonly identified as the longest river flowing entirely within India.',
  ),
  QuizQuestion(
    subject: 'Geography',
    topic: 'Indian Geography',
    prompt: 'The Standard Meridian of India is:',
    options: ['68°7′ E', '75° E', '82°30′ E', '90° E'],
    answer: 2,
    explanation: 'India uses 82°30′ E longitude as its Standard Meridian.',
  ),
  QuizQuestion(
    subject: 'Geography',
    topic: 'Indian Soils',
    prompt: 'Black soil is particularly suitable for the cultivation of:',
    options: ['Tea', 'Cotton', 'Jute', 'Rubber'],
    answer: 1,
    explanation:
        'Black soil retains moisture and is traditionally associated with cotton cultivation.',
  ),
  QuizQuestion(
    subject: 'Geography',
    topic: 'Indian Geography',
    prompt: 'The Western Ghats run broadly parallel to which coast of India?',
    options: [
      'Bay of Bengal coast',
      'Arabian Sea coast',
      'Odisha coast',
      'Coromandel coast'
    ],
    answer: 1,
    explanation:
        'The Western Ghats run parallel to the western coast along the Arabian Sea.',
  ),
  QuizQuestion(
    subject: 'Economy',
    topic: 'Banking',
    prompt: 'Which institution is responsible for monetary policy in India?',
    options: [
      'SEBI',
      'NITI Aayog',
      'Reserve Bank of India',
      'Finance Commission'
    ],
    answer: 2,
    explanation:
        'The Reserve Bank of India is India’s central bank and conducts monetary policy.',
  ),
  QuizQuestion(
    subject: 'Economy',
    topic: 'Public Finance',
    prompt:
        'The Goods and Services Tax was introduced through which Constitutional Amendment?',
    options: ['91st', '97th', '101st', '103rd'],
    answer: 2,
    explanation:
        'The 101st Constitutional Amendment Act, 2016 enabled the introduction of GST.',
  ),
  QuizQuestion(
    subject: 'Economy',
    topic: 'Banking',
    prompt: 'The Reserve Bank of India began operations in:',
    options: ['1921', '1935', '1947', '1949'],
    answer: 1,
    explanation:
        'The RBI commenced operations on 1 April 1935; it was nationalised in 1949.',
  ),
  QuizQuestion(
    subject: 'Environment',
    topic: 'Biodiversity',
    prompt:
        'The Ramsar Convention is primarily associated with conservation of:',
    options: ['Deserts', 'Wetlands', 'Mountain ranges', 'Coral minerals'],
    answer: 1,
    explanation:
        'The Ramsar Convention is an international treaty for the conservation and wise use of wetlands.',
  ),
  QuizQuestion(
    subject: 'Environment',
    topic: 'Conservation',
    prompt: 'Project Tiger was launched in India in:',
    options: ['1969', '1973', '1980', '1986'],
    answer: 1,
    explanation:
        'Project Tiger was launched in 1973 to support tiger conservation.',
  ),
  QuizQuestion(
    subject: 'Science and Technology',
    topic: 'Biology',
    prompt: 'The double-helix model is associated with the structure of:',
    options: ['RNA polymerase', 'DNA', 'Cell membrane', 'Ribosome'],
    answer: 1,
    explanation: 'The double-helix model describes the structure of DNA.',
  ),
];
