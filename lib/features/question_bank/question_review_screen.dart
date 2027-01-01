import 'package:flutter/material.dart';
import '../../data/models/question_record.dart';
import '../../data/services/question_bank_repository.dart';

/// Human review queue for imported and AI-drafted questions.
class QuestionReviewScreen extends StatefulWidget {
  const QuestionReviewScreen({super.key});
  @override
  State<QuestionReviewScreen> createState() => _QuestionReviewScreenState();
}

class _QuestionReviewScreenState extends State<QuestionReviewScreen> {
  final _repository = QuestionBankRepository();
  List<QuestionRecord> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pending = await _repository.listQuestions(
          status: QuestionReviewStatus.pendingReview);
      final flagged =
          await _repository.listQuestions(status: QuestionReviewStatus.flagged);
      if (mounted)
        setState(() {
          _items = [...pending, ...flagged];
          _loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = e.toString();
          _loading = false;
        });
    }
  }

  Future<void> _review(
      QuestionRecord question, QuestionReviewStatus status) async {
    final note = status == QuestionReviewStatus.validated
        ? 'Manually reviewed in app. Confirmed against the source shown.'
        : 'Flagged for further editorial review.';
    await _repository.updateReviewStatus(question.id, status, note: note);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null)
      return Center(child: Text('Could not load review queue: $_error'));
    if (_items.isEmpty)
      return const Center(
          child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
            'No questions are waiting for review. New imported and AI-drafted questions appear here.'),
      ));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Review queue · ${_items.length}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text(
          'Approval is a human editorial action. Check the original source and every answer statement before activating a question.',
          style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 12),
      ..._items.map((q) => Card(
              child: Padding(
            padding: const EdgeInsets.all(14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 6, children: [
                Chip(label: Text(q.sourceType.name)),
                Chip(label: Text(q.subject)),
                Chip(label: Text(q.topic)),
              ]),
              Text(q.prompt,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...List.generate(
                  q.options.length,
                  (i) => Text(
                      '${i + 1}. ${q.options[i]}${i == q.correctOption ? '  ✓ proposed answer' : ''}')),
              const SizedBox(height: 8),
              Text(q.explanation),
              const SizedBox(height: 8),
              Text('Source: ${q.sourceTitle}\n${q.sourceReference}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (q.reviewNote.isNotEmpty)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(q.reviewNote,
                        style: const TextStyle(
                            color: Colors.orange, fontSize: 12))),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                    child: FilledButton.icon(
                        onPressed: () =>
                            _review(q, QuestionReviewStatus.validated),
                        icon: const Icon(Icons.verified_outlined),
                        label: const Text('Approve'))),
                const SizedBox(width: 8),
                Expanded(
                    child: OutlinedButton.icon(
                        onPressed: () =>
                            _review(q, QuestionReviewStatus.flagged),
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text('Flag'))),
              ]),
            ]),
          ))),
    ]);
  }
}
