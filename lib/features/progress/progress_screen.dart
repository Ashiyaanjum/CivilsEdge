import 'package:flutter/material.dart';

import '../../shared/widgets/stat_card.dart';

/// Summarises the practice results accumulated during the current app session.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.answered, required this.correct});

  final int answered;
  final int correct;

  String get accuracy => answered == 0 ? 'Not started' : '${(correct * 100 / answered).round()}%';

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Your progress', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          StatCard(label: 'Questions attempted', value: answered.toString(), icon: Icons.assignment_turned_in_outlined),
          const SizedBox(height: 10),
          StatCard(label: 'Correct answers', value: correct.toString(), icon: Icons.check_circle_outline),
          const SizedBox(height: 10),
          StatCard(label: 'Accuracy', value: accuracy, icon: Icons.insights),
          const SizedBox(height: 18),
          const Text('Progress is held in memory in this build and resets when the app restarts.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      );
}
