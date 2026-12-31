import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upsc_quiz_master/main.dart';

void main() {
  testWidgets('shows UPSC Quiz Master dashboard and navigation', (tester) async {
    await tester.pumpWidget(const UpscQuizMasterApp());
    expect(find.text('UPSC Quiz Master'), findsOneWidget);
    expect(find.text('Build your UPSC edge.'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
  });

  testWidgets('practice screen allows answering a question', (tester) async {
    await tester.pumpWidget(const UpscQuizMasterApp());
    await tester.tap(find.text('Practice').last);
    await tester.pumpAndSettle();
    expect(find.text('PRACTICE MODE'), findsOneWidget);
    await tester.tap(find.byType(RadioListTile<int>).first);
    await tester.pump();
    expect(find.text('Check answer'), findsOneWidget);
    await tester.tap(find.text('Check answer'));
    await tester.pump();
    expect(find.text('Correct answer'), findsOneWidget);
  });
}
