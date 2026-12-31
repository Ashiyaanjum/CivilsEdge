import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upsc_quiz_master/main.dart';

void main() {
  testWidgets('shows UPSC Quiz Master dashboard and navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UpscQuizMasterApp());
    expect(find.text('UPSC Quiz Master'), findsOneWidget);
    expect(find.textContaining('Your UPSC journey'), findsOneWidget);
    expect(find.text('Question bank'), findsOneWidget);
    expect(find.text('My notes'), findsOneWidget);
  });

  testWidgets('news section is reachable from the main navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UpscQuizMasterApp());
    await tester.tap(find.text('News').last);
    await tester.pump();
    expect(find.text('Current Affairs & News'), findsOneWidget);
    expect(find.text('Required publishers'), findsOneWidget);
  });

  testWidgets('practice screen displays a question and answer choices',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UpscQuizMasterApp());
    await tester.tap(find.text('Practice').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('STARTER PRACTICE'), findsOneWidget);
    expect(
        find.textContaining('Which Part of the Constitution'), findsOneWidget);
    expect(find.text('Part III'), findsOneWidget);
    expect(find.text('Part IV'), findsOneWidget);
  });

  testWidgets('practice questions can be filtered by subject', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UpscQuizMasterApp());
    await tester.tap(find.text('Practice').last);
    await tester.pump();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Geography').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Which is the longest river'), findsOneWidget);
  });
}
