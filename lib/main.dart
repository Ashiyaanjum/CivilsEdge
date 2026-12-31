import 'package:flutter/material.dart';

void main() => runApp(const UpscQuizMasterApp());

const navy = Color(0xFF142B4A);
const questions = <QuizQuestion>[
  QuizQuestion(
    subject: 'Indian Polity', topic: 'Constitution',
    prompt: 'Which part of the Constitution of India deals with Fundamental Rights?',
    options: ['Part II', 'Part III', 'Part IV', 'Part IVA'], answer: 1,
    explanation: 'Part III (Articles 12–35) contains the Fundamental Rights.',
  ),
  QuizQuestion(
    subject: 'Geography', topic: 'Physical Geography',
    prompt: 'Which of the following is the longest river that flows entirely within India?',
    options: ['Ganga', 'Godavari', 'Narmada', 'Krishna'], answer: 1,
    explanation: 'The Godavari is commonly identified as the longest river flowing entirely within India.',
  ),
  QuizQuestion(
    subject: 'Modern History', topic: 'National Movement',
    prompt: 'The Indian National Congress was founded in which year?',
    options: ['1885', '1887', '1905', '1911'], answer: 0,
    explanation: 'The Indian National Congress was founded in 1885.',
  ),
  QuizQuestion(
    subject: 'Economy', topic: 'Banking',
    prompt: 'Which institution is responsible for monetary policy in India?',
    options: ['SEBI', 'NITI Aayog', 'Reserve Bank of India', 'Finance Commission'], answer: 2,
    explanation: 'The Reserve Bank of India is India’s central bank and conducts monetary policy.',
  ),
  QuizQuestion(
    subject: 'Environment', topic: 'Biodiversity',
    prompt: 'The Ramsar Convention is primarily associated with the conservation of:',
    options: ['Deserts', 'Wetlands', 'Mountain ranges', 'Coral minerals'], answer: 1,
    explanation: 'The Ramsar Convention is an international treaty for the conservation and wise use of wetlands.',
  ),
];

class QuizQuestion {
  const QuizQuestion({required this.subject, required this.topic, required this.prompt, required this.options, required this.answer, required this.explanation});
  final String subject, topic, prompt, explanation;
  final List<String> options;
  final int answer;
}

class UpscQuizMasterApp extends StatelessWidget {
  const UpscQuizMasterApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'UPSC Quiz Master',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: navy, brightness: Brightness.light), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF5F7FB), appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: navy, elevation: 0)),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8EAFE0), brightness: Brightness.dark), useMaterial3: true),
    themeMode: ThemeMode.system,
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  int answered = 0;
  int correct = 0;
  final Set<int> completed = {};
  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      PracticeScreen(onResult: (index, isCorrect) {
        if (!completed.contains(index)) {
          setState(() { completed.add(index); answered++; if (isCorrect) correct++; });
        }
      }),
      _subjects(),
      _progress(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('UPSC Quiz Master', style: TextStyle(fontWeight: FontWeight.w800)), actions: [IconButton(tooltip: 'About', onPressed: () => showAboutDialog(context: context, applicationName: 'UPSC Quiz Master', applicationVersion: '1.0.0', children: const [Text('Offline-first UPSC Prelims practice. Your progress stays on this device in this starter build.')] ), icon: const Icon(Icons.info_outline))]),
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: 'Practice'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Subjects'),
        NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
      ]),
    );
  }

  Widget _dashboard() => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, Color(0xFF315B88)]), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('YOUR PREPARATION, ONE DAY AT A TIME', style: TextStyle(color: Color(0xFFCFDDF0), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
      SizedBox(height: 12), Text('Build your UPSC edge.', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
      SizedBox(height: 8), Text('Practice concepts. Learn from explanations. Track your consistency.', style: TextStyle(color: Colors.white70, height: 1.4)),
    ])),
    const SizedBox(height: 18),
    Row(children: [Expanded(child: _stat('Attempted', '$answered', Icons.edit_note)), const SizedBox(width: 10), Expanded(child: _stat('Correct', '$correct', Icons.check_circle_outline)), const SizedBox(width: 10), Expanded(child: _stat('Accuracy', answered == 0 ? '—' : '${(correct * 100 / answered).round()}%', Icons.track_changes))]),
    const SizedBox(height: 22), const Text('Continue learning', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    _actionCard('Daily practice', 'Short, focused questions with explanations.', Icons.play_circle_outline, () => setState(() => tab = 1)),
    _actionCard('Explore subjects', 'Browse the core areas of General Studies.', Icons.library_books_outlined, () => setState(() => tab = 2)),
    _actionCard('Your progress', 'Review your attempts and accuracy.', Icons.insights_outlined, () => setState(() => tab = 3)),
    const SizedBox(height: 12), const Text('Starter question bank · More questions and note-import features can be added in later builds.', style: TextStyle(color: Colors.grey, fontSize: 12)),
  ]);

  Widget _subjects() {
    final grouped = <String, int>{};
    for (final q in questions) { grouped[q.subject] = (grouped[q.subject] ?? 0) + 1; }
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('General Studies', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6), const Text('Choose a subject to practise its available questions.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 16),
      ...grouped.entries.map((e) => Card(child: ListTile(leading: const CircleAvatar(backgroundColor: Color(0xFFE6EDF7), child: Icon(Icons.menu_book, color: navy)), title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text('${e.value} starter questions'), trailing: const Icon(Icons.chevron_right), onTap: () => setState(() => tab = 1)))),
    ]);
  }

  Widget _progress() => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Your progress', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 14),
    _stat('Questions attempted', '$answered', Icons.assignment_turned_in_outlined),
    const SizedBox(height: 10), _stat('Correct answers', '$correct', Icons.check_circle_outline),
    const SizedBox(height: 10), _stat('Accuracy', answered == 0 ? 'Not started' : '${(correct * 100 / answered).round()}%', Icons.insights),
    const SizedBox(height: 18), const Text('Progress is held in memory in this starter build and resets when the app restarts.', style: TextStyle(color: Colors.grey, fontSize: 12)),
  ]);

  Widget _stat(String label, String value, IconData icon) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: navy), const SizedBox(height: 10), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey))])));
  Widget _actionCard(String title, String subtitle, IconData icon, VoidCallback onTap) => Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(leading: Icon(icon, color: navy, size: 28), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: const Icon(Icons.arrow_forward_ios, size: 15), onTap: onTap));
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.onResult});
  final void Function(int, bool) onResult;
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}
class _PracticeScreenState extends State<PracticeScreen> {
  int index = 0;
  int? selected;
  bool submitted = false;
  @override
  Widget build(BuildContext context) {
    final q = questions[index];
    return ListView(padding: const EdgeInsets.all(18), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('PRACTICE MODE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, color: navy)), Text('${index + 1} / ${questions.length}', style: const TextStyle(color: Colors.grey))]),
      const SizedBox(height: 10), LinearProgressIndicator(value: (index + 1) / questions.length, borderRadius: BorderRadius.circular(10)),
      const SizedBox(height: 20), Wrap(spacing: 8, children: [Chip(label: Text(q.subject)), Chip(label: Text(q.topic))]),
      const SizedBox(height: 14), Text(q.prompt, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, height: 1.4)),
      const SizedBox(height: 18),
      ...List.generate(q.options.length, (i) {
        final isAnswer = i == q.answer;
        final isSelected = selected == i;
        Color? bg;
        Color? border;
        if (submitted && isAnswer) { bg = Colors.green.withValues(alpha: .12); border = Colors.green; }
        else if (submitted && isSelected && !isAnswer) { bg = Colors.red.withValues(alpha: .10); border = Colors.red; }
        else if (isSelected) { bg = Theme.of(context).colorScheme.primaryContainer; border = Theme.of(context).colorScheme.primary; }
        return Card(color: bg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: border ?? Colors.transparent)), child: RadioListTile<int>(value: i, groupValue: selected, onChanged: submitted ? null : (v) => setState(() => selected = v), title: Text(q.options[i]), contentPadding: const EdgeInsets.symmetric(horizontal: 8)));
      }),
      if (submitted) Card(color: Theme.of(context).colorScheme.surfaceContainerHighest, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(selected == q.answer ? 'Correct answer' : 'Review this concept', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text(q.explanation)]))),
      const SizedBox(height: 12),
      FilledButton(onPressed: !submitted && selected != null ? () { setState(() => submitted = true); widget.onResult(index, selected == q.answer); } : submitted ? () => setState(() { index = (index + 1) % questions.length; selected = null; submitted = false; }) : null, child: Text(submitted ? (index == questions.length - 1 ? 'Restart practice' : 'Next question') : 'Check answer')),
      if (!submitted) TextButton(onPressed: () => setState(() { index = (index + 1) % questions.length; selected = null; }), child: const Text('Skip question')),
    ]);
  }
}
