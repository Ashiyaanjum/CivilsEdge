import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const UpscQuizMasterApp());
const navy = Color(0xFF142B4A);
const apiRoot = 'https://cortexdesk.in';
const officialPapersUrl = 'https://www.upsc.gov.in/previous-exam-details/?q=Civil+Services';
const ndliUrl = 'https://test.ndl.iitkgp.ac.in/cd_document/upsc_cs/upsc_cse/01_prelim_root';

class QuizQuestion {
  const QuizQuestion({required this.subject, required this.topic, required this.prompt, required this.options, required this.answer, required this.explanation});
  final String subject, topic, prompt, explanation;
  final List<String> options;
  final int answer;
}
const starterQuestions = <QuizQuestion>[
  QuizQuestion(subject: 'Indian Polity', topic: 'Constitution', prompt: 'Which part of the Constitution of India deals with Fundamental Rights?', options: ['Part II', 'Part III', 'Part IV', 'Part IVA'], answer: 1, explanation: 'Part III (Articles 12–35) contains the Fundamental Rights.'),
  QuizQuestion(subject: 'Geography', topic: 'Physical Geography', prompt: 'Which is the longest river that flows entirely within India?', options: ['Ganga', 'Godavari', 'Narmada', 'Krishna'], answer: 1, explanation: 'The Godavari is commonly identified as the longest river flowing entirely within India.'),
  QuizQuestion(subject: 'Modern History', topic: 'National Movement', prompt: 'The Indian National Congress was founded in which year?', options: ['1885', '1887', '1905', '1911'], answer: 0, explanation: 'The Indian National Congress was founded in 1885.'),
  QuizQuestion(subject: 'Economy', topic: 'Banking', prompt: 'Which institution is responsible for monetary policy in India?', options: ['SEBI', 'NITI Aayog', 'Reserve Bank of India', 'Finance Commission'], answer: 2, explanation: 'The Reserve Bank of India is India’s central bank and conducts monetary policy.'),
  QuizQuestion(subject: 'Environment', topic: 'Biodiversity', prompt: 'The Ramsar Convention is primarily associated with conservation of:', options: ['Deserts', 'Wetlands', 'Mountain ranges', 'Coral minerals'], answer: 1, explanation: 'The Ramsar Convention is an international treaty for the conservation and wise use of wetlands.'),
];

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

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.onResult});
  final void Function(int, bool) onResult;
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}
class _PracticeScreenState extends State<PracticeScreen> {
  int index = 0; int? selected; bool submitted = false;
  @override
  Widget build(BuildContext context) {
    final q = starterQuestions[index];
    return ListView(padding: const EdgeInsets.all(18), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('STARTER PRACTICE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, color: navy)), Text((index + 1).toString() + ' / ' + starterQuestions.length.toString(), style: const TextStyle(color: Colors.grey))]),
      const SizedBox(height: 10), LinearProgressIndicator(value: (index + 1) / starterQuestions.length, borderRadius: BorderRadius.circular(10)),
      const SizedBox(height: 20), Wrap(spacing: 8, children: [Chip(label: Text(q.subject)), Chip(label: Text(q.topic))]),
      const SizedBox(height: 14), Text(q.prompt, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, height: 1.4)),
      const SizedBox(height: 18),
      ...List.generate(q.options.length, (i) => Card(color: submitted && i == q.answer ? Colors.green.withValues(alpha: .12) : submitted && selected == i ? Colors.red.withValues(alpha: .10) : null, child: RadioListTile<int>(value: i, groupValue: selected, onChanged: submitted ? null : (v) => setState(() => selected = v), title: Text(q.options[i]), contentPadding: const EdgeInsets.symmetric(horizontal: 8)))),
      if (submitted) Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(q.explanation))),
      const SizedBox(height: 12),
      FilledButton(onPressed: !submitted && selected != null ? () { setState(() => submitted = true); widget.onResult(index, selected == q.answer); } : submitted ? () => setState(() { index = (index + 1) % starterQuestions.length; selected = null; submitted = false; }) : null, child: Text(submitted ? 'Next question' : 'Check answer')),
      if (!submitted) TextButton(onPressed: () => setState(() { index = (index + 1) % starterQuestions.length; selected = null; }), child: const Text('Skip question')),
    ]);
  }
}

class OnlineBankScreen extends StatefulWidget {
  const OnlineBankScreen({super.key});
  @override
  State<OnlineBankScreen> createState() => _OnlineBankScreenState();
}
class _OnlineBankScreenState extends State<OnlineBankScreen> {
  bool loading = false; bool loadingMore = false; String? error; String? nextCursor; String search = '';
  List<Map<String, dynamic>> papers = []; List<Map<String, dynamic>> questions = [];
  final controller = TextEditingController();
  @override
  void initState() { super.initState(); refresh(); }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  Future<void> refresh() async {
    setState(() { loading = true; error = null; });
    try {
      final responses = await Future.wait([
        http.get(Uri.parse(apiRoot + '/api/open/papers')).timeout(const Duration(seconds: 25)),
        http.get(Uri.parse(apiRoot + '/api/open/questions?limit=100')).timeout(const Duration(seconds: 25)),
      ]);
      if (responses[0].statusCode != 200 || responses[1].statusCode != 200) throw Exception('HTTP ' + responses[0].statusCode.toString() + '/' + responses[1].statusCode.toString());
      final pj = jsonDecode(responses[0].body); final qj = jsonDecode(responses[1].body);
      final pl = pj is Map ? (pj['papers'] ?? pj['items'] ?? []) : pj;
      final ql = qj is Map ? (qj['questions'] ?? qj['items'] ?? qj['data'] ?? []) : qj;
      if (!mounted) return;
      setState(() {
        papers = pl is List ? pl.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => e['bank'] == 'pyq' || (e['exam']?.toString().contains('cse_prelims') ?? false)).toList() : [];
        questions = ql is List ? ql.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];
        nextCursor = qj is Map ? (qj['nextCursor'] ?? qj['next_cursor'])?.toString() : null;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = 'Could not refresh online data. Check your connection. Details: ' + e.toString(); });
    }
  }
  Future<void> loadMore() async {
    if (loadingMore || nextCursor == null || nextCursor!.isEmpty) return;
    setState(() => loadingMore = true);
    try {
      final uri = Uri.https('cortexdesk.in', '/api/open/questions', {'limit': '100', 'cursor': nextCursor!});
      final response = await http.get(uri).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) throw Exception('HTTP ' + response.statusCode.toString());
      final body = jsonDecode(response.body);
      final rows = body is Map ? (body['questions'] ?? body['items'] ?? body['data'] ?? []) : body;
      if (!mounted) return;
      setState(() {
        if (rows is List) questions.addAll(rows.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
        nextCursor = body is Map ? (body['nextCursor'] ?? body['next_cursor'])?.toString() : null;
        loadingMore = false;
      });
    } catch (e) {
      if (mounted) setState(() { loadingMore = false; error = 'Could not load the next question batch: ' + e.toString(); });
    }
  }
  String questionText(Map<String, dynamic> q) => (q['question'] ?? q['questionText'] ?? q['prompt'] ?? q['stem'] ?? q['text'] ?? '').toString();
  List<Map<String, dynamic>> get filtered => questions.where((q) => questionText(q).toLowerCase().contains(search.toLowerCase())).toList();
  Future<void> openLink(String value) async {
    if (value.isEmpty) return;
    final uri = Uri.parse(value.startsWith('http') ? value : apiRoot + value);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link.')));
  }
  @override
  Widget build(BuildContext context) => RefreshIndicator(onRefresh: refresh, child: ListView(padding: const EdgeInsets.all(16), children: [
    Row(children: [const Expanded(child: Text('Online question bank', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))), IconButton(onPressed: loading ? null : refresh, icon: const Icon(Icons.refresh))]),
    const Text('Public UPSC paper catalogue and question records. Internet is required to refresh.', style: TextStyle(color: Colors.grey)),
    const SizedBox(height: 12), if (loading) const LinearProgressIndicator(),
    if (error != null) Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(error!), OutlinedButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh), label: const Text('Try again'))]))),
    if (!loading && error == null) Card(child: ListTile(leading: const Icon(Icons.cloud_done, color: Colors.green), title: Text(papers.length.toString() + ' papers found'), subtitle: Text(questions.length.toString() + ' question records loaded from public API'))),
    const SizedBox(height: 12), const Text('Previous-year papers', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    if (papers.isEmpty && !loading) const Text('No paper records returned. Open the official UPSC archive below.', style: TextStyle(color: Colors.grey)),
    ...papers.map((p) => Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.picture_as_pdf)), title: Text((p['title'] ?? 'UPSC paper').toString()), subtitle: Text((p['year'] ?? 'Year n/a').toString() + ' · ' + (p['questionCount'] ?? '—').toString() + ' questions'), trailing: const Icon(Icons.open_in_new, size: 18), onTap: () => openLink((p['pdfUrl'] ?? '').toString())))),
    const SizedBox(height: 12), const Text('Search loaded question records', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), TextField(controller: controller, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search question text', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))), onChanged: (v) => setState(() => search = v)),
    const SizedBox(height: 8),
    ...filtered.take(60).map((q) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(questionText(q).isEmpty ? 'Question record without a recognised text field' : questionText(q), style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 5), Text('Year: ' + (q['year'] ?? 'Not supplied').toString() + ' · Subject: ' + (q['subject'] ?? 'Not classified').toString(), style: const TextStyle(color: Colors.grey, fontSize: 12)),
    ])))),
    if (nextCursor != null && nextCursor!.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: OutlinedButton.icon(onPressed: loadingMore ? null : loadMore, icon: loadingMore ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.expand_more), label: const Text('Load next 100 questions'))),
    const SizedBox(height: 12), const Text('Official and archival sources', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    ListTile(leading: const Icon(Icons.account_balance), title: const Text('UPSC official previous exam details'), subtitle: const Text('Official question papers and notices'), trailing: const Icon(Icons.open_in_new), onTap: () => openLink(officialPapersUrl)),
    ListTile(leading: const Icon(Icons.library_books), title: const Text('National Digital Library of India'), subtitle: const Text('Prelims archive from 2009 onward'), trailing: const Icon(Icons.open_in_new), onTap: () => openLink(ndliUrl)),
    const Padding(padding: EdgeInsets.all(8), child: Text('The online bank depends on the public API and is not guaranteed to contain every historical question. Verify questions and answer keys against official papers and keys.', style: TextStyle(color: Colors.grey, fontSize: 12))),
  ]));
}

class NoteFile {
  NoteFile({required this.name, required this.path, required this.size, required this.addedAt});
  final String name, path; final int size, addedAt;
  Map<String, dynamic> toJson() => {'name': name, 'path': path, 'size': size, 'addedAt': addedAt};
  factory NoteFile.fromJson(Map<String, dynamic> j) => NoteFile(name: j['name'], path: j['path'], size: j['size'] ?? 0, addedAt: j['addedAt'] ?? 0);
}
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}
class _NotesScreenState extends State<NotesScreen> {
  static const storageKey = 'upsc_notes_v1';
  final List<NoteFile> files = []; bool loading = true; String? message;
  @override
  void initState() { super.initState(); loadFiles(); }
  Future<void> loadFiles() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(storageKey) ?? [];
    files..clear()..addAll(raw.map((s) => NoteFile.fromJson(jsonDecode(s) as Map<String, dynamic>)).where((n) => File(n.path).existsSync()));
    if (mounted) setState(() => loading = false);
  }
  Future<void> saveFiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(storageKey, files.map((f) => jsonEncode(f.toJson())).toList());
  }
  Future<void> pickFiles() async {
    setState(() => message = null);
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['pdf', 'docx', 'pptx', 'txt', 'jpg', 'jpeg', 'png']);
      if (result == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final noteDir = Directory(dir.path + '/study_notes');
      if (!await noteDir.exists()) await noteDir.create(recursive: true);
      var added = 0;
      for (final picked in result.files) {
        final sourcePath = picked.path;
        if (sourcePath == null) continue;
        final safeName = picked.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
        final target = File(noteDir.path + '/' + DateTime.now().microsecondsSinceEpoch.toString() + '_' + safeName);
        await File(sourcePath).copy(target.path);
        files.insert(0, NoteFile(name: picked.name, path: target.path, size: picked.size, addedAt: DateTime.now().millisecondsSinceEpoch));
        added++;
      }
      await saveFiles();
      if (mounted) setState(() => message = added.toString() + ' file(s) saved on this device.');
    } catch (e) { if (mounted) setState(() => message = 'Could not import files: ' + e.toString()); }
  }
  Future<void> deleteFile(NoteFile note) async {
    try { final f = File(note.path); if (await f.exists()) await f.delete(); } catch (_) {}
    files.remove(note); await saveFiles(); if (mounted) setState(() {});
  }
  String sizeLabel(int bytes) => bytes < 1048576 ? (bytes / 1024).ceil().toString() + ' KB' : (bytes / 1048576).toStringAsFixed(1) + ' MB';
  IconData fileIcon(String name) {
    final ext = name.split('.').last.toLowerCase();
    if (ext == 'pdf') return Icons.picture_as_pdf;
    if (['jpg', 'jpeg', 'png'].contains(ext)) return Icons.image_outlined;
    if (ext == 'pptx') return Icons.slideshow;
    if (ext == 'docx') return Icons.description_outlined;
    return Icons.text_snippet_outlined;
  }
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [const Expanded(child: Text('My notes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))), FilledButton.icon(onPressed: pickFiles, icon: const Icon(Icons.upload_file), label: const Text('Upload'))]),
      const SizedBox(height: 6), const Text('Add study material. Files are copied into this app’s private storage on your phone.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Row(children: [Icon(Icons.folder_copy_outlined), SizedBox(width: 8), Text('Supported formats', style: TextStyle(fontWeight: FontWeight.bold))]),
        SizedBox(height: 8), Text('PDF · DOCX · PPTX · TXT · JPG · JPEG · PNG'),
        SizedBox(height: 6), Text('Upload and local storage are enabled. OCR, handwriting recognition, text extraction and AI question generation are not included yet.', style: TextStyle(color: Colors.grey, fontSize: 12)),
      ]))),
      if (message != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(message!, style: const TextStyle(color: Colors.green))),
      const SizedBox(height: 8), Text('Saved files (' + files.length.toString() + ')', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      if (files.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: Column(children: [Icon(Icons.note_add_outlined, size: 42, color: Colors.grey), SizedBox(height: 8), Text('No notes uploaded yet'), Text('Tap Upload to add your first file.', style: TextStyle(color: Colors.grey))]))),
      ...files.map((note) => Card(child: ListTile(
        leading: Icon(fileIcon(note.name)), title: Text(note.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(sizeLabel(note.size) + ' · ' + DateTime.fromMillisecondsSinceEpoch(note.addedAt).toLocal().toString().split('.').first),
        onTap: () async { final result = await OpenFilex.open(note.path); if (mounted && result.type != ResultType.done) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open file: ' + result.message))); },
        trailing: IconButton(tooltip: 'Delete note', icon: const Icon(Icons.delete_outline), onPressed: () => deleteFile(note)),
      ))),
      const SizedBox(height: 10), OutlinedButton.icon(onPressed: pickFiles, icon: const Icon(Icons.add), label: const Text('Upload more notes')),
    ]);
  }
}
