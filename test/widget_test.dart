import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upsc_quiz_master/main.dart';

void main() {
  testWidgets('shows UPSC Quiz Master dashboard and navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UpscQuizMasterApp());
    expect(find.text('UPSC Quiz Master'), findsOneWidget);
    expect(find.text('Build your UPSC edge.'), findsOneWidget);
    expect(find.text('Question bank'), findsOneWidget);
    expect(find.text('My notes'), findsOneWidget);
  });

  testWidgets('practice screen displays a question and answer choices', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UpscQuizMasterApp());
    await tester.tap(find.text('Practice').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('STARTER PRACTICE'), findsOneWidget);
    expect(find.textContaining('Which part of the Constitution'), findsOneWidget);
    expect(find.text('Part III'), findsOneWidget);
    expect(find.text('Part IV'), findsOneWidget);
  });
}
