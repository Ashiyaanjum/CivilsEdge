import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features/news/news_screen.dart';

import 'app_theme.dart';
import '../data/services/progress_repository.dart';
import '../core/constants/app_constants.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/notes/notes_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/question_bank/online_bank_screen.dart';

/// Root widget for the UPSC Quiz Master application.
class UpscQuizMasterApp extends StatelessWidget {
  const UpscQuizMasterApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'UPSC Quiz Master',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      );
}

/// Owns navigation state and the small amount of session-level practice data.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  int answered = 0;
  int correct = 0;
  final ProgressRepository progressRepository = ProgressRepository();
  final List<Widget?> cachedFeaturePages = List<Widget?>.filled(6, null);

  @override
  void initState() {
    super.initState();
    _restoreProgress();
  }

  Future<void> _restoreProgress() async {
    try {
      final saved = await progressRepository.load();
      if (!mounted) return;
      setState(() {
        answered = saved.answered;
        correct = saved.correct;
      });
    } catch (_) {
      // The app remains usable if local preferences are temporarily unavailable.
    }
  }

  Future<void> resetProgress() async {
    try {
      await progressRepository.reset();
      if (!mounted) return;
      setState(() {
        answered = 0;
        correct = 0;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not reset saved progress.')),
      );
    }
  }

  void recordAnswer(int questionIndex, bool isCorrect) {
    setState(() {
      answered++;
      if (isCorrect) correct++;
    });
    progressRepository.save(answered: answered, correct: correct).catchError((_) {
      // Keep the current session usable if persistence fails.
    });
  }

  Widget _createFeaturePage(int index) => switch (index) {
        1 => PracticeScreen(onResult: recordAnswer),
        2 => const OnlineBankScreen(),
        3 => const NotesScreen(),
        5 => const NewsScreen(),
        _ => const SizedBox.shrink(),
      };

  @override
  Widget build(BuildContext context) {
    final pages = List<Widget>.generate(6, (index) {
      if (index == 0) {
        return DashboardScreen(
          answered: answered,
          correct: correct,
          onPractice: () => setState(() => selectedTab = 1),
          onQuestionBank: () => setState(() => selectedTab = 2),
          onNotes: () => setState(() => selectedTab = 3),
        );
      }
      if (index == 4) {
        return ProgressScreen(
          answered: answered,
          correct: correct,
          onReset: resetProgress,
        );
      }

      if (index == selectedTab) {
        cachedFeaturePages[index] ??= _createFeaturePage(index);
      }
      return cachedFeaturePages[index] ?? const SizedBox.shrink();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('UPSC Quiz Master', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'About',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'UPSC Quiz Master',
              applicationVersion: '2.0.0',
              children: [
                const Text('Online question catalogue and a private, on-device notes library. Internet is required to refresh online data.'),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse(privacyPolicyUrl), mode: LaunchMode.externalApplication),
                  child: Text('Privacy policy'),
                ),
              ],
            ),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(index: selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: 'Practice'),
          NavigationDestination(icon: Icon(Icons.cloud_download_outlined), selectedIcon: Icon(Icons.cloud_download), label: 'Question bank'),
          NavigationDestination(icon: Icon(Icons.note_add_outlined), selectedIcon: Icon(Icons.note_add), label: 'My notes'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.newspaper_outlined), selectedIcon: Icon(Icons.newspaper), label: 'News'),
        ],
      ),
    );
  }
}
