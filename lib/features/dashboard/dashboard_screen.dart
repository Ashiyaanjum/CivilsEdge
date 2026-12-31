import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/stat_card.dart';

/// Calm home screen with small, achievable preparation actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.answered,
    required this.correct,
    required this.onPractice,
    required this.onQuestionBank,
    required this.onNotes,
  });

  final int answered;
  final int correct;
  final VoidCallback onPractice;
  final VoidCallback onQuestionBank;
  final VoidCallback onNotes;

  String get accuracy =>
      answered == 0 ? '—' : '${(correct * 100 / answered).round()}%';

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: softSage,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('A LITTLE PROGRESS, EVERY DAY',
                    style: TextStyle(
                        color: navyLight,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                Text('Your UPSC journey,\none calm step at a time.',
                    style: TextStyle(
                        color: mutedInk,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        height: 1.2)),
                SizedBox(height: 9),
                Text(
                    'Learn with curiosity. Practise with purpose. Come back stronger.',
                    style: TextStyle(color: Color(0xFF657168), height: 1.45)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Your progress',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: mutedInk)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: StatCard(
                    label: 'Attempted',
                    value: answered.toString(),
                    icon: Icons.edit_note)),
            const SizedBox(width: 9),
            Expanded(
                child: StatCard(
                    label: 'Correct',
                    value: correct.toString(),
                    icon: Icons.check_circle_outline)),
            const SizedBox(width: 9),
            Expanded(
                child: StatCard(
                    label: 'Accuracy',
                    value: accuracy,
                    icon: Icons.track_changes)),
          ]),
          const SizedBox(height: 22),
          const Text('Pick up where you left off',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: mutedInk)),
          const SizedBox(height: 10),
          _ActionCard(
              title: 'Daily practice',
              subtitle: 'Build confidence one question at a time.',
              icon: Icons.play_circle_outline,
              onTap: onPractice),
          _ActionCard(
              title: 'Question library',
              subtitle: 'Explore available questions and previous papers.',
              icon: Icons.menu_book_outlined,
              onTap: onQuestionBank),
          _ActionCard(
              title: 'My study notes',
              subtitle: 'Keep your learning material together on this device.',
              icon: Icons.note_alt_outlined,
              onTap: onNotes),
          const SizedBox(height: 10),
          const Text(
              'Small steps count. Your progress is saved as you practise.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF7A817A), fontSize: 12)),
        ],
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 9),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: softSage, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: navy),
          ),
          title: Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: mutedInk)),
          subtitle: Text(subtitle),
          trailing:
              const Icon(Icons.arrow_forward_ios, size: 14, color: navyLight),
          onTap: onTap,
        ),
      );
}
