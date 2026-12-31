import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/stat_card.dart';

/// Landing page with preparation metrics and shortcuts to the main study areas.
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

  String get accuracy => answered == 0 ? '—' : '${(correct * 100 / answered).round()}%';

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [navy, Color(0xFF315B88)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR PREPARATION, ONE DAY AT A TIME', style: TextStyle(color: Color(0xFFCFDDF0), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('Build your UPSC edge.', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Practice concepts. Explore previous papers. Keep your notes together.', style: TextStyle(color: Colors.white70, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: StatCard(label: 'Attempted', value: answered.toString(), icon: Icons.edit_note)),
            const SizedBox(width: 10),
            Expanded(child: StatCard(label: 'Correct', value: correct.toString(), icon: Icons.check_circle_outline)),
            const SizedBox(width: 10),
            Expanded(child: StatCard(label: 'Accuracy', value: accuracy, icon: Icons.track_changes)),
          ]),
          const SizedBox(height: 22),
          const Text('Continue learning', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _ActionCard(title: 'Daily practice', subtitle: 'Try the built-in starter questions.', icon: Icons.play_circle_outline, onTap: onPractice),
          _ActionCard(title: 'Online question bank', subtitle: 'Refresh public question data and browse previous papers.', icon: Icons.cloud_download_outlined, onTap: onQuestionBank),
          _ActionCard(title: 'Upload your notes', subtitle: 'Keep PDFs, documents and images on this phone.', icon: Icons.note_add_outlined, onTap: onNotes),
        ],
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 9),
        child: ListTile(
          leading: Icon(icon, color: navy, size: 28),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15),
          onTap: onTap,
        ),
      );
}
