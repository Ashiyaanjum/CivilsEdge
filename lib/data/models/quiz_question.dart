/// A single multiple-choice question used by the offline practice experience.
class QuizQuestion {
  const QuizQuestion({required this.subject, required this.topic, required this.prompt, required this.options, required this.answer, required this.explanation});
  final String subject, topic, prompt, explanation;
  final List<String> options;
  final int answer;
}

/// Small offline set available even when the phone has no network connection.
const starterQuestions = <QuizQuestion>[
  QuizQuestion(subject: 'Indian Polity', topic: 'Constitution', prompt: 'Which part of the Constitution of India deals with Fundamental Rights?', options: ['Part II', 'Part III', 'Part IV', 'Part IVA'], answer: 1, explanation: 'Part III (Articles 12–35) contains the Fundamental Rights.'),
  QuizQuestion(subject: 'Geography', topic: 'Physical Geography', prompt: 'Which is the longest river that flows entirely within India?', options: ['Ganga', 'Godavari', 'Narmada', 'Krishna'], answer: 1, explanation: 'The Godavari is commonly identified as the longest river flowing entirely within India.'),
  QuizQuestion(subject: 'Modern History', topic: 'National Movement', prompt: 'The Indian National Congress was founded in which year?', options: ['1885', '1887', '1905', '1911'], answer: 0, explanation: 'The Indian National Congress was founded in 1885.'),
  QuizQuestion(subject: 'Economy', topic: 'Banking', prompt: 'Which institution is responsible for monetary policy in India?', options: ['SEBI', 'NITI Aayog', 'Reserve Bank of India', 'Finance Commission'], answer: 2, explanation: 'The Reserve Bank of India is India’s central bank and conducts monetary policy.'),
  QuizQuestion(subject: 'Environment', topic: 'Biodiversity', prompt: 'The Ramsar Convention is primarily associated with conservation of:', options: ['Deserts', 'Wetlands', 'Mountain ranges', 'Coral minerals'], answer: 1, explanation: 'The Ramsar Convention is an international treaty for the conservation and wise use of wetlands.'),
];
