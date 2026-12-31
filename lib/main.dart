import 'package:flutter/material.dart';

import 'features/notes/notes_screen.dart';
import 'features/practice/practice_screen.dart';
import 'features/question_bank/online_bank_screen.dart';

void main() => runApp(const UpscQuizMasterApp());

const navy = Color(0xFF142B4A);
const apiRoot = 'https://cortexdesk.in';
const officialPapersUrl = 'https://www.upsc.gov.in/previous-exam-details/?q=Civil+Services';
const ndliUrl = 'https://test.ndl.iitkgp.ac.in/cd_document/upsc_cs/upsc_cse/01_prelim_root';

class UpscQuizMasterApp extends StatelessWidget {
  const UpscQuizMasterApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'UPSC Quiz Master', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: navy), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF5F7FB), appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: navy, elevation: 0)),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8EAFE0), brightness: Brightness.dark), useMaterial3: true),
    themeMode: ThemeMode.system, home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0, answered = 0, correct = 0;
  final Set<int> completed = {};
  @override
  Widget build(BuildContext context) {
    final currentPage = tab == 0 ? _dashboard()
      : tab == 1 ? PracticeScreen(onResult: (index, isCorrect) {
          if (!completed.contains(index)) setState(() { completed.add(index); answered++; if (isCorrect) correct++; });
        })
      : tab == 2 ? const OnlineBankScreen()
      : tab == 3 ? const NotesScreen()
      : _progress();
    return Scaffold(
      appBar: AppBar(title: const Text('UPSC Quiz Master', style: TextStyle(fontWeight: FontWeight.w800)), actions: [IconButton(tooltip: 'About', onPressed: () => showAboutDialog(context: context, applicationName: 'UPSC Quiz Master', applicationVersion: '1.1.0', children: const [Text('Online question catalogue and a private, on-device notes library. Internet is required to refresh online data.')] ), icon: const Icon(Icons.info_outline))]),
      body: SafeArea(child: currentPage),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: 'Practice'),
        NavigationDestination(icon: Icon(Icons.cloud_download_outlined), selectedIcon: Icon(Icons.cloud_download), label: 'Question bank'),
        NavigationDestination(icon: Icon(Icons.note_add_outlined), selectedIcon: Icon(Icons.note_add), label: 'My notes'),
        NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
      ]),
    );
  }
  Widget _dashboard() => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, Color(0xFF315B88)]), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('YOUR PREPARATION, ONE DAY AT A TIME', style: TextStyle(color: Color(0xFFCFDDF0), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
      SizedBox(height: 12), Text('Build your UPSC edge.', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
      SizedBox(height: 8), Text('Practice concepts. Explore previous papers. Keep your notes together.', style: TextStyle(color: Colors.white70, height: 1.4)),
    ])),
    const SizedBox(height: 18),
    Row(children: [Expanded(child: _stat('Attempted', answered.toString(), Icons.edit_note)), const SizedBox(width: 10), Expanded(child: _stat('Correct', correct.toString(), Icons.check_circle_outline)), const SizedBox(width: 10), Expanded(child: _stat('Accuracy', answered == 0 ? '—' : ((correct * 100 / answered).round().toString() + '%'), Icons.track_changes))]),
    const SizedBox(height: 22), const Text('Continue learning', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    _actionCard('Daily practice', 'Try the built-in starter questions.', Icons.play_circle_outline, () => setState(() => tab = 1)),
    _actionCard('Online question bank', 'Refresh public question data and browse previous papers.', Icons.cloud_download_outlined, () => setState(() => tab = 2)),
    _actionCard('Upload your notes', 'Keep PDFs, documents and images on this phone.', Icons.note_add_outlined, () => setState(() => tab = 3)),
  ]);
  Widget _progress() => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Your progress', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 14), _stat('Questions attempted', answered.toString(), Icons.assignment_turned_in_outlined),
    const SizedBox(height: 10), _stat('Correct answers', correct.toString(), Icons.check_circle_outline),
    const SizedBox(height: 10), _stat('Accuracy', answered == 0 ? 'Not started' : ((correct * 100 / answered).round().toString() + '%'), Icons.insights),
    const SizedBox(height: 18), const Text('Progress is held in memory in this build and resets when the app restarts.', style: TextStyle(color: Colors.grey, fontSize: 12)),
  ]);
  Widget _stat(String label, String value, IconData icon) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: navy), const SizedBox(height: 10), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey))])));
  Widget _actionCard(String title, String subtitle, IconData icon, VoidCallback onTap) => Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(leading: Icon(icon, color: navy, size: 28), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: const Icon(Icons.arrow_forward_ios, size: 15), onTap: onTap));
}

