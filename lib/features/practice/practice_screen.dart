import 'package:flutter/material.dart';

import '../../data/models/quiz_question.dart';

/// Presents one question at a time and reports the first submitted result.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.onResult});
  final void Function(int, bool) onResult;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int index = 0;
  String selectedSubject = 'All subjects';
  int? selected;
  bool submitted = false;

  List<QuizQuestion> get activeQuestions => selectedSubject == 'All subjects'
      ? starterQuestions
      : starterQuestions
          .where((question) => question.subject == selectedSubject)
          .toList();

  @override
  Widget build(BuildContext context) {
    final questions = activeQuestions;
    final question = questions[index % questions.length];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('STARTER PRACTICE',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: Color(0xFF142B4A))),
            Text('${index + 1} / ${questions.length}',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: selectedSubject,
          decoration: const InputDecoration(
            labelText: 'Filter by subject',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          items: [
            'All subjects',
            ...starterQuestions
                .map((question) => question.subject)
                .toSet()
                .toList()
              ..sort(),
          ]
              .map((subject) =>
                  DropdownMenuItem(value: subject, child: Text(subject)))
              .toList(),
          onChanged: (subject) {
            if (subject == null) return;
            setState(() {
              selectedSubject = subject;
              index = 0;
              selected = null;
              submitted = false;
            });
          },
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
            value: (index + 1) / questions.length,
            borderRadius: BorderRadius.circular(10)),
        const SizedBox(height: 20),
        Wrap(spacing: 8, children: [
          Chip(label: Text(question.subject)),
          Chip(label: Text(question.topic))
        ]),
        const SizedBox(height: 14),
        Text(question.prompt,
            style: const TextStyle(
                fontSize: 19, fontWeight: FontWeight.bold, height: 1.4)),
        const SizedBox(height: 18),
        ...List.generate(question.options.length, (optionIndex) {
          final isCorrectAnswer = submitted && optionIndex == question.answer;
          final isIncorrectSelection = submitted &&
              selected == optionIndex &&
              optionIndex != question.answer;
          return Card(
            color: isCorrectAnswer
                ? Colors.green.withValues(alpha: .12)
                : isIncorrectSelection
                    ? Colors.red.withValues(alpha: .10)
                    : null,
            child: RadioListTile<int>(
              value: optionIndex,
              groupValue: selected,
              onChanged: submitted
                  ? null
                  : (value) => setState(() => selected = value),
              title: Text(question.options[optionIndex]),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          );
        }),
        if (submitted)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(question.explanation))),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: selected == null
              ? null
              : () {
                  if (submitted) {
                    setState(() {
                      index = (index + 1) % questions.length;
                      selected = null;
                      submitted = false;
                    });
                    return;
                  }
                  setState(() => submitted = true);
                  widget.onResult(index, selected == question.answer);
                },
          child: Text(submitted ? 'Next question' : 'Check answer'),
        ),
        if (!submitted)
          TextButton(
            onPressed: () => setState(() {
              index = (index + 1) % questions.length;
              selected = null;
            }),
            child: const Text('Skip question'),
          ),
      ],
    );
  }
}
