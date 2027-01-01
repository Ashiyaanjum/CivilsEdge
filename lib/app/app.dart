import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../data/services/progress_repository.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/news/news_screen.dart';
import '../features/notes/notes_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/question_bank/online_bank_screen.dart';
import 'app_theme.dart';

/// Root application with persisted appearance preferences.
class UpscQuizMasterApp extends StatefulWidget {
  const UpscQuizMasterApp({super.key});

  @override
  State<UpscQuizMasterApp> createState() => _UpscQuizMasterAppState();
}

class _UpscQuizMasterAppState extends State<UpscQuizMasterApp> {
  ThemeMode _themeMode = ThemeMode.system;
  String _paletteId = 'navy_gold';

  static const _themeModeKey = 'appearance.theme_mode';
  static const _paletteKey = 'appearance.palette';

  static const _palettes = <String, Color>{
    'navy_gold': navy,
    'sage': Color(0xFF66836D),
    'terracotta': Color(0xFFAD6650),
    'plum': Color(0xFF80658D),
    'ocean': Color(0xFF397B91),
  };

  @override
  void initState() {
    super.initState();
    _restoreAppearance();
  }

  Future<void> _restoreAppearance() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final mode = preferences.getString(_themeModeKey);
      final palette = preferences.getString(_paletteKey);
      if (!mounted) return;
      setState(() {
        _themeMode = ThemeMode.values.firstWhere(
          (item) => item.name == mode,
          orElse: () => ThemeMode.system,
        );
        _paletteId = _palettes.containsKey(palette) ? palette! : 'navy_gold';
      });
    } catch (_) {
      // Default system appearance remains available if preferences fail.
    }
  }

  Future<void> _saveAppearance(ThemeMode mode, String paletteId) async {
    setState(() {
      _themeMode = mode;
      _paletteId = paletteId;
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_themeModeKey, mode.name);
      await preferences.setString(_paletteKey, paletteId);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
            content:
                Text('Appearance changed, but could not save the preference.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final seed = _palettes[_paletteId] ?? navy;
    return MaterialApp(
      title: 'UPSC Quiz Master',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seed: seed),
      darkTheme: AppTheme.dark(seed: seed),
      themeMode: _themeMode,
      home: HomeScreen(
        themeMode: _themeMode,
        paletteId: _paletteId,
        palettes: _palettes,
        onAppearanceChanged: _saveAppearance,
      ),
    );
  }
}

/// Owns navigation state and session-level practice data.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.themeMode,
    required this.paletteId,
    required this.palettes,
    required this.onAppearanceChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final String paletteId;
  final Map<String, Color> palettes;
  final Future<void> Function(ThemeMode, String) onAppearanceChanged;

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
    progressRepository
        .save(answered: answered, correct: correct)
        .catchError((_) {});
  }

  Widget _createFeaturePage(int index) => switch (index) {
        1 => PracticeScreen(onResult: recordAnswer),
        2 => const OnlineBankScreen(),
        3 => const NotesScreen(),
        5 => const NewsScreen(),
        _ => const SizedBox.shrink(),
      };

  Future<void> _showAppearanceSettings() async {
    var selectedMode = widget.themeMode;
    var selectedPalette = widget.paletteId;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('Make your study space feel comfortable.',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 18),
                Text('Display mode',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.phone_android),
                        label: Text('System')),
                    ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light')),
                    ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark')),
                  ],
                  selected: {selectedMode},
                  onSelectionChanged: (values) {
                    setSheetState(() => selectedMode = values.first);
                    widget.onAppearanceChanged(selectedMode, selectedPalette);
                  },
                ),
                const SizedBox(height: 22),
                Text('Colour theme',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: widget.palettes.entries.map((entry) {
                    final selected = selectedPalette == entry.key;
                    return Tooltip(
                      message: switch (entry.key) {
                        'navy_gold' => 'Navy and gold',
                        'sage' => 'Soft sage',
                        'terracotta' => 'Warm terracotta',
                        'plum' => 'Gentle plum',
                        'ocean' => 'Calm ocean',
                        _ => entry.key,
                      },
                      child: InkWell(
                        onTap: () {
                          setSheetState(() => selectedPalette = entry.key);
                          widget.onAppearanceChanged(
                              selectedMode, selectedPalette);
                        },
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                            color: entry.value,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.transparent,
                              width: selected ? 3 : 0,
                            ),
                          ),
                          child: selected
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Text('Your choice is saved on this device.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
        title: const Text('UPSC Quiz Master',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Appearance settings',
            onPressed: _showAppearanceSettings,
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            tooltip: 'About',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'UPSC Quiz Master',
              applicationVersion: '2.0.0',
              children: [
                const Text(
                    'Online question catalogue and a private, on-device notes library. Internet is required to refresh online data.'),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse(privacyPolicyUrl),
                      mode: LaunchMode.externalApplication),
                  child: const Text('Privacy policy'),
                ),
              ],
            ),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(child: IndexedStack(index: selectedTab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) => setState(() => selectedTab = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.quiz_outlined),
              selectedIcon: Icon(Icons.quiz),
              label: 'Practice'),
          NavigationDestination(
              icon: Icon(Icons.cloud_download_outlined),
              selectedIcon: Icon(Icons.cloud_download),
              label: 'Question bank'),
          NavigationDestination(
              icon: Icon(Icons.note_add_outlined),
              selectedIcon: Icon(Icons.note_add),
              label: 'My notes'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Progress'),
          NavigationDestination(
              icon: Icon(Icons.newspaper_outlined),
              selectedIcon: Icon(Icons.newspaper),
              label: 'News'),
        ],
      ),
    );
  }
}
