import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Displays public paper metadata and the question records returned by the API.
class OnlineBankScreen extends StatefulWidget {
  const OnlineBankScreen({super.key});

  @override
  State<OnlineBankScreen> createState() => _OnlineBankScreenState();
}

class _OnlineBankScreenState extends State<OnlineBankScreen> {
  static const String cacheKey = 'online_question_bank_cache_v1';
  bool showingCachedData = false;
  DateTime? lastUpdatedAt;
  bool loading = false;
  bool loadingMore = false;
  String? error;
  String? nextCursor;
  String search = '';
  List<Map<String, dynamic>> papers = [];
  List<Map<String, dynamic>> questions = [];
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// Fetches paper metadata and the first page of questions together.
  Future<void> refresh() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final responses = await Future.wait([
        http.get(Uri.parse('$apiRoot/api/open/papers')).timeout(const Duration(seconds: 25)),
        http.get(Uri.parse('$apiRoot/api/open/questions?limit=100')).timeout(const Duration(seconds: 25)),
      ]);

      if (responses[0].statusCode != 200 || responses[1].statusCode != 200) {
        throw Exception('HTTP ${responses[0].statusCode}/${responses[1].statusCode}');
      }

      final paperJson = jsonDecode(responses[0].body);
      final questionJson = jsonDecode(responses[1].body);
      final paperRows = paperJson is Map ? (paperJson['papers'] ?? paperJson['items'] ?? []) : paperJson;
      final questionRows = questionJson is Map
          ? (questionJson['questions'] ?? questionJson['items'] ?? questionJson['data'] ?? [])
          : questionJson;

      final parsedPapers = paperRows is List
          ? paperRows.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).where((row) =>
              row['bank'] == 'pyq' || (row['exam']?.toString().contains('cse_prelims') ?? false)).toList()
          : <Map<String, dynamic>>[];
      final parsedQuestions = questionRows is List
          ? questionRows.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList()
          : <Map<String, dynamic>>[];
      final cursor = questionJson is Map ? (questionJson['nextCursor'] ?? questionJson['next_cursor'])?.toString() : null;

      await _saveCache(parsedPapers, parsedQuestions, cursor);
      if (!mounted) return;
      setState(() {
        papers = parsedPapers;
        questions = parsedQuestions;
        nextCursor = cursor;
        lastUpdatedAt = DateTime.now();
        showingCachedData = false;
        loading = false;
      });
    } catch (exception) {
      final restored = await _restoreCachedData();
      if (!mounted) return;
      setState(() {
        loading = false;
        error = restored
            ? 'You are offline or the service is unavailable. Showing the last saved question data.'
            : 'Could not refresh online data. Check your connection and try again. Details: $exception';
      });
    }
  }


  /// Saves the most recently loaded bank so it remains readable offline.
  Future<void> _saveCache(
    List<Map<String, dynamic>> savedPapers,
    List<Map<String, dynamic>> savedQuestions,
    String? cursor,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(cacheKey, jsonEncode({
        'papers': savedPapers,
        'questions': savedQuestions,
        'nextCursor': cursor,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      }));
    } catch (_) {
      // Network results remain usable even if local caching is unavailable.
    }
  }

  /// Restores the last successful response when a refresh cannot reach the API.
  Future<bool> _restoreCachedData() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(cacheKey);
      if (raw == null) return false;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return false;

      final cachedPapers = decoded['papers'];
      final cachedQuestions = decoded['questions'];
      if (cachedPapers is! List || cachedQuestions is! List) return false;

      if (!mounted) return false;
      setState(() {
        papers = cachedPapers.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList();
        questions = cachedQuestions.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList();
        nextCursor = decoded['nextCursor']?.toString();
        final timestamp = decoded['updatedAt'];
        lastUpdatedAt = timestamp is int ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
        showingCachedData = true;
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Requests the next page only when the server supplies a continuation cursor.
  Future<void> loadMore() async {
    if (loadingMore || nextCursor == null || nextCursor!.isEmpty) return;
    setState(() => loadingMore = true);

    try {
      final uri = Uri.https('cortexdesk.in', '/api/open/questions', {'limit': '100', 'cursor': nextCursor!});
      final response = await http.get(uri).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');

      final body = jsonDecode(response.body);
      final rows = body is Map ? (body['questions'] ?? body['items'] ?? body['data'] ?? []) : body;
      if (!mounted) return;
      setState(() {
        if (rows is List) {
          questions.addAll(rows.whereType<Map>().map((row) => Map<String, dynamic>.from(row)));
        }
        nextCursor = body is Map ? (body['nextCursor'] ?? body['next_cursor'])?.toString() : null;
        loadingMore = false;
      });
      await _saveCache(papers, questions, nextCursor);
      if (mounted) setState(() {
      });
    } catch (exception) {
      if (mounted) setState(() {
        loadingMore = false;
        error = 'Could not load the next question batch: $exception';
      });
    }
  }

  String questionText(Map<String, dynamic> question) =>
      (question['question'] ?? question['questionText'] ?? question['prompt'] ?? question['stem'] ?? question['text'] ?? '').toString();

  List<Map<String, dynamic>> get filteredQuestions => questions
      .where((question) => questionText(question).toLowerCase().contains(search.toLowerCase()))
      .toList();

  Future<void> openLink(String value) async {
    if (value.isEmpty) return;
    final uri = Uri.parse(value.startsWith('http') ? value : '$apiRoot$value');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link.')));
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              const Expanded(child: Text('Online question bank', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
              IconButton(onPressed: loading ? null : refresh, icon: const Icon(Icons.refresh)),
            ]),
            const Text('Public UPSC paper catalogue and question records. Internet is required to refresh.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            if (loading) const LinearProgressIndicator(),
            if (error != null)
              Card(child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(error!),
                  OutlinedButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh), label: const Text('Try again')),
                ]),
              )),
            if (!loading && error == null)
              Card(child: ListTile(
                leading: const Icon(Icons.cloud_done, color: Colors.green),
                title: Text('${papers.length} papers found'),
                subtitle: Text(showingCachedData
                    ? 'Offline copy · last refreshed ${lastUpdatedAt?.toLocal().toString().split('.').first ?? 'date unavailable'}'
                    : '${questions.length} question records loaded from public API'),
              )),
            const SizedBox(height: 12),
            const Text('Previous-year papers', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            if (papers.isEmpty && !loading)
              const Text('No paper records returned. Open the official UPSC archive below.', style: TextStyle(color: Colors.grey)),
            ...papers.map((paper) => Card(child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.picture_as_pdf)),
                  title: Text((paper['title'] ?? 'UPSC paper').toString()),
                  subtitle: Text('${paper['year'] ?? 'Year n/a'} · ${paper['questionCount'] ?? '—'} questions'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => openLink((paper['pdfUrl'] ?? '').toString()),
                ))),
            const SizedBox(height: 12),
            const Text('Search loaded question records', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search question text', border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
              onChanged: (value) => setState(() => search = value),
            ),
            const SizedBox(height: 8),
            ...filteredQuestions.take(60).map((question) => Card(child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(questionText(question).isEmpty ? 'Question record without a recognised text field' : questionText(question), style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    Text('Year: ${question['year'] ?? 'Not supplied'} · Subject: ${question['subject'] ?? 'Not classified'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ]),
                ))),
            if (nextCursor != null && nextCursor!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton.icon(
                  onPressed: loadingMore ? null : loadMore,
                  icon: loadingMore ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.expand_more),
                  label: const Text('Load next 100 questions'),
                ),
              ),
            const SizedBox(height: 12),
            const Text('Official and archival sources', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ListTile(leading: const Icon(Icons.account_balance), title: const Text('UPSC official previous exam details'), subtitle: const Text('Official question papers and notices'), trailing: const Icon(Icons.open_in_new), onTap: () => openLink(officialPapersUrl)),
            ListTile(leading: const Icon(Icons.library_books), title: const Text('National Digital Library of India'), subtitle: const Text('Prelims archive from 2009 onward'), trailing: const Icon(Icons.open_in_new), onTap: () => openLink(ndliUrl)),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('The online bank depends on the public API and is not guaranteed to contain every historical question. Verify questions and answer keys against official papers and keys.', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      );
}
