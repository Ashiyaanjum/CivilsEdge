import 'package:flutter/material.dart';
import '../../data/services/internet_research_question_pipeline.dart';
import '../../data/services/question_bank_repository.dart';
import '../../data/services/question_generation_service.dart';
import '../../data/models/question_record.dart';
import 'question_review_screen.dart';

/// Lets learners create source-attributed drafts from public HTTPS reports/articles.
class InternetResearchScreen extends StatefulWidget {
  const InternetResearchScreen({super.key});
  @override
  State<InternetResearchScreen> createState() => _InternetResearchScreenState();
}

class _InternetResearchScreenState extends State<InternetResearchScreen> {
  final _url = TextEditingController();
  final _title = TextEditingController();
  final _subject = TextEditingController();
  final _topic = TextEditingController();
  final _repository = QuestionBankRepository();
  final _generator = QuestionGenerationService();
  DateTime _sourceDate = DateTime.now();
  int _count = 10;
  QuestionSourceType _sourceType = QuestionSourceType.internetResearch;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _url.dispose();
    _title.dispose();
    _subject.dispose();
    _topic.dispose();
    _repository.close();
    _generator.close();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_url.text.trim().isEmpty ||
        _title.text.trim().isEmpty ||
        _subject.text.trim().isEmpty ||
        _topic.text.trim().isEmpty) {
      setState(() =>
          _message = 'Complete the source URL, title, subject and topic.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final pipeline = InternetResearchQuestionPipeline(
          repository: _repository, generator: _generator);
      final result = await pipeline.generateFromUrl(
        url: _url.text.trim(),
        sourceTitle: _title.text.trim(),
        subject: _subject.text.trim(),
        topic: _topic.text.trim(),
        sourceDate: _sourceDate.toIso8601String().substring(0, 10),
        count: _count,
        sourceType: _sourceType,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message =
            '${result.inserted} draft(s) saved for review. ${result.duplicates} duplicate(s) skipped.';
      });
    } catch (error) {
      if (mounted)
        setState(() {
          _busy = false;
          _message = 'Research generation failed: $error';
        });
    }
  }

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Research a public source',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text(
            'Use a government report, official release or reputable educational page. The AI will draft original questions from extracted page text; it will not copy a question bank.',
            style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 14),
        TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
                labelText: 'HTTPS source URL', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
            controller: _title,
            decoration: const InputDecoration(
                labelText: 'Source title / publisher',
                border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
            controller: _subject,
            decoration: const InputDecoration(
                labelText: 'Subject', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
            controller: _topic,
            decoration: const InputDecoration(
                labelText: 'Topic / chapter', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy
              ? null
              : () async {
                  final date = await showDatePicker(
                      context: context,
                      initialDate: _sourceDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 1)));
                  if (date != null) setState(() => _sourceDate = date);
                },
          icon: const Icon(Icons.calendar_today),
          label: Text(
              'Source date: ${_sourceDate.toIso8601String().substring(0, 10)}'),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<QuestionSourceType>(
          value: _sourceType,
          decoration: const InputDecoration(
              labelText: 'Question classification',
              border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(
                value: QuestionSourceType.internetResearch,
                child: Text('Internet-researched')),
            DropdownMenuItem(
                value: QuestionSourceType.aiGenerated,
                child: Text('AI-generated from this evidence')),
          ],
          onChanged: _busy
              ? null
              : (value) => setState(() =>
                  _sourceType = value ?? QuestionSourceType.internetResearch),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<int>(
          value: _count,
          decoration: const InputDecoration(
              labelText: 'Draft count', border: OutlineInputBorder()),
          items: const [5, 10, 20, 30, 50]
              .map((n) =>
                  DropdownMenuItem(value: n, child: Text('$n questions')))
              .toList(),
          onChanged:
              _busy ? null : (value) => setState(() => _count = value ?? 10),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child:
                Text(_message!, style: const TextStyle(color: Colors.orange)),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _busy ? null : _generate,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.auto_awesome),
          label: Text(_busy
              ? 'Researching and generating...'
              : 'Generate question drafts'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const QuestionReviewScreen())),
          icon: const Icon(Icons.fact_check_outlined),
          label: const Text('Open editorial review queue'),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: Text(
              'Generated items remain pending review. Verify factual claims, dates, answer keys and original source attribution before approval. PDF extraction and image OCR are not supported in this first integration.',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
        ),
      ]);
}
