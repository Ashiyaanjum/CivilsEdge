import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/question_record.dart';
import '../../data/models/starter_question_records.dart';
import '../../data/services/question_bank_repository.dart';

enum DynamicQuizMode { practice, mockTest, revision }

/// Randomised practice and mock tests backed by the persistent question bank.
class DynamicQuizScreen extends StatefulWidget {
  const DynamicQuizScreen({super.key, this.onResult});
  final void Function(int, bool)? onResult;
  @override
  State<DynamicQuizScreen> createState() => _DynamicQuizScreenState();
}

class _DynamicQuizScreenState extends State<DynamicQuizScreen> {
  final _repository = QuestionBankRepository();
  final _random = Random();
  DynamicQuizMode _mode = DynamicQuizMode.practice;
  String _subject = 'All subjects';
  int _requestedCount = 50;
  final _customCountController = TextEditingController(text: '50');
  List<QuestionRecord> _questions = [];
  final Map<String, bool> _results = {};
  final Map<String, int?> _answers = {};
  final Set<String> _bookmarks = {};
  List<int> _optionOrder = [];
  int _index = 0;
  int? _selectedDisplayOption;
  bool _submitted = false;
  bool _loading = true;
  bool _finished = false;
  String? _error;
  Timer? _timer;
  int _secondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    _prepareQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _customCountController.dispose();
    _repository.close();
    super.dispose();
  }

  Future<void> _prepareQuiz() async {
    setState(() {
      _loading = true;
      _error = null;
      _finished = false;
    });
    try {
      await _repository.seedIfEmpty(buildStarterQuestionRecords());
      final requested = _requestedCount.clamp(1, 200);
      final questions = await _repository.selectQuiz(
        count: requested,
        subject: _subject == 'All subjects' ? null : _subject,
        revisionOnly: _mode == DynamicQuizMode.revision,
        random: _random,
      );
      final bookmarks = await _repository.bookmarkedIds();
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _bookmarks
          ..clear()
          ..addAll(bookmarks);
        _results.clear();
        _answers.clear();
        _index = 0;
        _selectedDisplayOption = null;
        _submitted = false;
        _loading = false;
        _optionOrder = questions.isEmpty
            ? []
            : List<int>.generate(questions.first.options.length, (i) => i)
          ..shuffle(_random);
      });
      if (_mode == DynamicQuizMode.mockTest && questions.isNotEmpty) {
        _startTimer(questions.length * 60);
      } else {
        _timer?.cancel();
      }
    } catch (exception) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = 'Could not open the local question bank: $exception';
        });
    }
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _secondsRemaining = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _finishQuiz();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  QuestionRecord get _question => _questions[_index];
  bool get _isMock => _mode == DynamicQuizMode.mockTest;
  int get _correctCount => _results.values.where((value) => value).length;
  int get _wrongCount => _results.values.where((value) => !value).length;
  int get _unansweredCount => _questions.length - _results.length;
  // Current multiple-choice scoring uses the GS Paper I scheme. CSAT gets
  // its own explicit paper blueprint and scoring policy in the next engine phase.
  double get _negativeMarks => _wrongCount * (2 / 3);
  double get _score => _correctCount * 2 - _negativeMarks;

  Future<void> _submitOrAdvance() async {
    if (_questions.isEmpty) return;
    if (!_isMock && !_submitted) {
      if (_selectedDisplayOption == null) return;
      final originalOption = _optionOrder[_selectedDisplayOption!];
      final correct = originalOption == _question.correctOption;
      await _repository.recordAttempt(
          questionId: _question.id,
          selectedOption: originalOption,
          isCorrect: correct,
          quizMode: _mode.name);
      _results[_question.id] = correct;
      _answers[_question.id] = originalOption;
      widget.onResult?.call(_index, correct);
      if (mounted) setState(() => _submitted = true);
      return;
    }
    if (_isMock) {
      if (_selectedDisplayOption != null &&
          !_results.containsKey(_question.id)) {
        final originalOption = _optionOrder[_selectedDisplayOption!];
        final correct = originalOption == _question.correctOption;
        await _repository.recordAttempt(
            questionId: _question.id,
            selectedOption: originalOption,
            isCorrect: correct,
            quizMode: _mode.name);
        _results[_question.id] = correct;
        _answers[_question.id] = originalOption;
        widget.onResult?.call(_index, correct);
      }
    }
    if (_index + 1 >= _questions.length) {
      _finishQuiz();
    } else {
      setState(() {
        _index++;
        _selectedDisplayOption = null;
        _submitted = false;
        _optionOrder =
            List<int>.generate(_questions[_index].options.length, (i) => i)
              ..shuffle(_random);
      });
    }
  }

  void _finishQuiz() {
    _timer?.cancel();
    if (mounted) setState(() => _finished = true);
  }

  Future<void> _toggleBookmark() async {
    final id = _question.id;
    final value = !_bookmarks.contains(id);
    await _repository.setBookmarked(id, value);
    if (mounted)
      setState(() => value ? _bookmarks.add(id) : _bookmarks.remove(id));
  }

  String _timeLabel() {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null)
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!),
          const SizedBox(height: 12),
          FilledButton(onPressed: _prepareQuiz, child: const Text('Try again')),
        ]),
      ));
    if (_finished) return _buildSummary();
    if (_questions.isEmpty)
      return _buildSetup(emptyRevision: _mode == DynamicQuizMode.revision);

    final q = _question;
    final correctDisplayIndex = _optionOrder.indexOf(q.correctOption);
    return ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [
        Expanded(
            child: Text(
                _mode == DynamicQuizMode.mockTest
                    ? 'MOCK TEST'
                    : _mode == DynamicQuizMode.revision
                        ? 'INCORRECT ANSWER REVISION'
                        : 'DYNAMIC PRACTICE',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, letterSpacing: .8))),
        if (_isMock)
          Chip(
              avatar: const Icon(Icons.timer_outlined, size: 17),
              label: Text(_timeLabel())),
        IconButton(
            tooltip: _bookmarks.contains(q.id)
                ? 'Remove bookmark'
                : 'Bookmark question',
            onPressed: _toggleBookmark,
            icon: Icon(_bookmarks.contains(q.id)
                ? Icons.bookmark
                : Icons.bookmark_border)),
      ]),
      Text(
          'Question ${_index + 1} of ${_questions.length} · ${_requestedCount} requested',
          style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: (_index + 1) / _questions.length),
      const SizedBox(height: 14),
      Wrap(spacing: 6, runSpacing: 4, children: [
        Chip(label: Text(q.subject)),
        Chip(label: Text(q.topic)),
        Chip(label: Text(q.difficulty.name)),
        Chip(label: Text(_sourceLabel(q.sourceType))),
        if (q.isAuthenticPyq) Chip(label: Text('UPSC PYQ ${q.examYear ?? ''}')),
      ]),
      const SizedBox(height: 12),
      Text(q.prompt,
          style: const TextStyle(
              fontSize: 19, fontWeight: FontWeight.w700, height: 1.4)),
      const SizedBox(height: 14),
      ...List.generate(_optionOrder.length, (displayIndex) {
        final originalIndex = _optionOrder[displayIndex];
        final isCorrect = _submitted && displayIndex == correctDisplayIndex;
        final isWrong =
            _submitted && displayIndex == _selectedDisplayOption && !isCorrect;
        return Card(
          color: isCorrect
              ? Colors.green.withValues(alpha: .12)
              : isWrong
                  ? Colors.red.withValues(alpha: .10)
                  : null,
          child: RadioListTile<int>(
            value: displayIndex,
            groupValue: _selectedDisplayOption,
            onChanged: _submitted
                ? null
                : (value) => setState(() => _selectedDisplayOption = value),
            title: Text(q.options[originalIndex]),
          ),
        );
      }),
      if (_submitted)
        Card(
            child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_results[q.id] == true ? 'Correct' : 'Not quite',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _results[q.id] == true ? Colors.green : Colors.red)),
            const SizedBox(height: 6),
            Text(q.explanation),
            const SizedBox(height: 6),
            Text('Source: ${q.sourceTitle}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ]),
        )),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: _selectedDisplayOption == null ? null : _submitOrAdvance,
        child: Text(_isMock
            ? (_index + 1 == _questions.length
                ? 'Finish mock test'
                : 'Save answer & next')
            : _submitted
                ? (_index + 1 == _questions.length
                    ? 'Finish practice'
                    : 'Next question')
                : 'Check answer'),
      ),
      TextButton(onPressed: _finishQuiz, child: const Text('End quiz')),
    ]);
  }

  Widget _buildSetup({bool emptyRevision = false}) {
    final subjects = ['All subjects', ...starterSubjects];
    final counts = {10, 20, 30, 50, 100, _requestedCount}.toList()..sort();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Dynamic question bank',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text(
          'Select a practice format. The app uses validated questions already stored on this device.'),
      const SizedBox(height: 16),
      SegmentedButton<DynamicQuizMode>(
        segments: const [
          ButtonSegment(
              value: DynamicQuizMode.practice,
              label: Text('Practice'),
              icon: Icon(Icons.school_outlined)),
          ButtonSegment(
              value: DynamicQuizMode.mockTest,
              label: Text('Mock test'),
              icon: Icon(Icons.timer_outlined)),
          ButtonSegment(
              value: DynamicQuizMode.revision,
              label: Text('Revision'),
              icon: Icon(Icons.replay)),
        ],
        selected: {_mode},
        onSelectionChanged: (value) => setState(() => _mode = value.first),
      ),
      const SizedBox(height: 14),
      DropdownButtonFormField<String>(
        value: _subject,
        decoration: const InputDecoration(
            labelText: 'Subject', border: OutlineInputBorder()),
        items: subjects
            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
            .toList(),
        onChanged: (value) =>
            setState(() => _subject = value ?? 'All subjects'),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<int>(
        value: _requestedCount,
        decoration: const InputDecoration(
            labelText: 'Question count', border: OutlineInputBorder()),
        items: counts
            .map((n) => DropdownMenuItem(value: n, child: Text('$n questions')))
            .toList(),
        onChanged: (value) => setState(() => _requestedCount = value ?? 50),
      ),
      const SizedBox(height: 10),
      TextField(
          controller: _customCountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              labelText: 'Custom count (optional)',
              border: OutlineInputBorder()),
          onChanged: (value) {
            final parsed = int.tryParse(value);
            if (parsed != null && parsed > 0)
              setState(() => _requestedCount = parsed.clamp(1, 200));
          }),
      if (emptyRevision)
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
              'No incorrectly answered questions are recorded yet. Complete some practice first.',
              style: TextStyle(color: Colors.orange)),
        ),
      const SizedBox(height: 16),
      FilledButton.icon(
          onPressed: _prepareQuiz,
          icon: const Icon(Icons.shuffle),
          label: const Text('Generate random quiz')),
      const SizedBox(height: 10),
      const Text(
          'If fewer validated questions exist than requested, the quiz uses the available unique questions. It does not invent or duplicate questions to fill the count.',
          style: TextStyle(color: Colors.grey, fontSize: 12)),
    ]);
  }

  Widget _buildSummary() {
    final attempted = _results.length;
    final correct = _correctCount;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.emoji_events_outlined, size: 56),
      const SizedBox(height: 10),
      const Text('Quiz complete',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                Text('$correct / $attempted',
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.bold)),
                const Text('Correct answers'),
                const SizedBox(height: 6),
                Text(
                    'Accuracy: ${attempted == 0 ? 0 : (correct * 100 / attempted).round()}%'),
                Text('Questions in this quiz: ${_questions.length}'),
              ]))),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _summaryMetric('Wrong', '$_wrongCount', Colors.red),
        _summaryMetric('Unanswered', '$_unansweredCount', Colors.orange),
        _summaryMetric(
            'Negative marks', _negativeMarks.toStringAsFixed(2), Colors.red),
        _summaryMetric(
            'GS-style score', _score.toStringAsFixed(2), Colors.indigo),
      ]),
      const SizedBox(height: 16),
      const Text('Weak areas to revise',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ..._topicPerformance()
          .entries
          .where((entry) => entry.value['accuracy']! < 60)
          .map((entry) => ListTile(
                leading: const Icon(Icons.priority_high, color: Colors.orange),
                title: Text(entry.key),
                subtitle: Text(
                    '${entry.value['correct']} correct of ${entry.value['attempted']} attempted · ${entry.value['accuracy']!.toStringAsFixed(0)}% accuracy'),
              )),
      if (_topicPerformance()
          .entries
          .every((entry) => entry.value['accuracy']! >= 60))
        const Text('No topic fell below 60% accuracy in this attempt.'),
      const SizedBox(height: 12),
      const Text('Subject and topic performance',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ..._topicPerformance().entries.map((entry) => ListTile(
            title: Text(entry.key),
            subtitle: Text(
                '${entry.value['correct']} / ${entry.value['attempted']} correct'),
            trailing: Text('${entry.value['accuracy']!.toStringAsFixed(0)}%'),
          )),
      const SizedBox(height: 12),
      const Text('Question review',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ..._questions.map((q) => ListTile(
            leading: Icon(
                !_results.containsKey(q.id)
                    ? Icons.radio_button_unchecked
                    : _results[q.id] == true
                        ? Icons.check_circle
                        : Icons.cancel,
                color: !_results.containsKey(q.id)
                    ? Colors.orange
                    : _results[q.id] == true
                        ? Colors.green
                        : Colors.red),
            title: Text(q.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(
                '${q.topic} · ${!_results.containsKey(q.id) ? 'Unanswered' : _results[q.id]! ? 'Correct' : 'Incorrect'}'),
          )),
      FilledButton(
          onPressed: _prepareQuiz, child: const Text('Generate another quiz')),
      OutlinedButton(
          onPressed: () => setState(() {
                _finished = false;
                _questions = [];
              }),
          child: const Text('Change quiz settings')),
    ]);
  }

  Map<String, Map<String, double>> _topicPerformance() {
    final totals = <String, Map<String, double>>{};
    for (final question in _questions) {
      if (!_results.containsKey(question.id)) continue;
      final key = '${question.subject} · ${question.topic}';
      final bucket = totals.putIfAbsent(
          key, () => {'correct': 0, 'attempted': 0, 'accuracy': 0});
      bucket['attempted'] = bucket['attempted']! + 1;
      if (_results[question.id] == true)
        bucket['correct'] = bucket['correct']! + 1;
    }
    for (final bucket in totals.values) {
      bucket['accuracy'] = bucket['attempted'] == 0
          ? 0
          : bucket['correct']! * 100 / bucket['attempted']!;
    }
    return totals;
  }

  Widget _summaryMetric(String label, String value, Color color) => SizedBox(
        width: 145,
        child: Card(
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(value,
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: color))
                  ],
                ))),
      );

  String _sourceLabel(QuestionSourceType source) => switch (source) {
        QuestionSourceType.uploadedNotes => 'Uploaded notes',
        QuestionSourceType.aiGenerated => 'AI generated',
        QuestionSourceType.internetResearch => 'Internet research',
        QuestionSourceType.authenticPyq => 'Authentic PYQ',
        QuestionSourceType.curatedPractice => 'Curated practice',
      };

  static const starterSubjects = [
    'Indian Polity',
    'Modern History',
    'Geography',
    'Economy',
    'Environment',
    'Science and Technology',
  ];
}
