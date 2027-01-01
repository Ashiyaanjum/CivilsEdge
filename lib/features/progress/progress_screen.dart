import 'package:flutter/material.dart';

import '../../shared/widgets/stat_card.dart';

/// Summarises persisted practice results and offers a deliberate reset action.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.answered,
    required this.correct,
    required this.onReset,
  });

  final int answered;
  final int correct;
  final Future<void> Function() onReset;

  String get accuracy =>
      answered == 0 ? 'Not started' : '${(correct * 100 / answered).round()}%';

  Future<void> _confirmReset(BuildContext context) async {
    if (answered == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset practice progress?'),
        content: const Text(
            'This clears the saved number of attempted and correct questions on this device. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed == true) await onReset();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Your progress',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          StatCard(
              label: 'Questions attempted',
              value: answered.toString(),
              icon: Icons.assignment_turned_in_outlined),
          const SizedBox(height: 10),
          StatCard(
              label: 'Correct answers',
              value: correct.toString(),
              icon: Icons.check_circle_outline),
          const SizedBox(height: 10),
          StatCard(label: 'Accuracy', value: accuracy, icon: Icons.insights),
          const SizedBox(height: 18),
          const Text('Your totals are saved locally on this device.',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: answered == 0 ? null : () => _confirmReset(context),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset progress'),
          ),
        ],
      );
}
