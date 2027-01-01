import 'dart:math';
import 'package:sqflite/sqflite.dart';
import '../models/question_record.dart';
import 'question_bank_database.dart';
import 'question_quality_validator.dart';
import 'question_selector.dart';

class QuestionInsertResult {
  const QuestionInsertResult(
      {required this.inserted,
      required this.duplicates,
      required this.flagged});
  final int inserted, duplicates, flagged;
}

class QuestionBankRepository {
  QuestionBankRepository({
    QuestionBankDatabase? database,
    QuestionQualityValidator validator = const QuestionQualityValidator(),
    QuestionSelector selector = const QuestionSelector(),
  })  : _provider = database ?? QuestionBankDatabase(),
        _validator = validator,
        _selector = selector;

  final QuestionBankDatabase _provider;
  final QuestionQualityValidator _validator;
  final QuestionSelector _selector;
  Future<Database> get _db => _provider.database;

  Future<void> seedIfEmpty(List<QuestionRecord> starter) async {
    final db = await _db;
    final count = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM questions')) ??
        0;
    if (count == 0) await insertBatch(starter);
  }

  Future<QuestionInsertResult> insertBatch(List<QuestionRecord> batch) async {
    final db = await _db;
    var inserted = 0, duplicates = 0, flagged = 0;
    await db.transaction((txn) async {
      for (final question in batch) {
        final issues = _validator.validate(question);
        final byId = await txn.query('questions',
            columns: ['id'],
            where: 'id = ?',
            whereArgs: [question.id],
            limit: 1);
        if (byId.isNotEmpty || await _isDuplicate(txn, question)) {
          duplicates++;
          continue;
        }
        final status = issues.isEmpty
            ? question.reviewStatus
            : QuestionReviewStatus.flagged;
        if (status == QuestionReviewStatus.flagged) flagged++;
        final stored = QuestionRecord(
          id: question.id,
          subject: question.subject,
          topic: question.topic,
          subtopic: question.subtopic,
          prompt: question.prompt,
          options: question.options,
          correctOption: question.correctOption,
          explanation: question.explanation,
          sourceType: question.sourceType,
          difficulty: question.difficulty,
          format: question.format,
          sourceTitle: question.sourceTitle,
          sourceReference: question.sourceReference,
          examYear: question.examYear,
          paper: question.paper,
          sourceDate: question.sourceDate,
          reviewStatus: status,
          reviewNote: issues.isEmpty ? question.reviewNote : issues.join(' '),
          createdAt: question.createdAt,
          updatedAt: question.updatedAt,
        );
        await txn.insert('questions', stored.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
        inserted++;
      }
    });
    return QuestionInsertResult(
        inserted: inserted, duplicates: duplicates, flagged: flagged);
  }

  Future<bool> _isDuplicate(Transaction txn, QuestionRecord question) async {
    final prompt = _validator.normalisePrompt(question.prompt);
    final rows = await txn.query('questions',
        columns: ['prompt'],
        where: 'subject = ? AND topic = ?',
        whereArgs: [question.subject, question.topic]);
    for (final row in rows) {
      final other = _validator.normalisePrompt(row['prompt'] as String);
      if (prompt == other || _similarity(prompt, other) >= .90) return true;
    }
    return false;
  }

  double _similarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final left = a.split(' ').toSet(), right = b.split(' ').toSet();
    return left.intersection(right).length / left.union(right).length;
  }

  Future<List<QuestionRecord>> listQuestions({
    String? subject,
    String? topic,
    QuestionReviewStatus? status,
    QuestionSourceType? sourceType,
  }) async {
    final clauses = <String>[], args = <Object?>[];
    if (subject != null) {
      clauses.add('subject = ?');
      args.add(subject);
    }
    if (topic != null) {
      clauses.add('topic = ?');
      args.add(topic);
    }
    if (status != null) {
      clauses.add('review_status = ?');
      args.add(status.name);
    }
    if (sourceType != null) {
      clauses.add('source_type = ?');
      args.add(sourceType.name);
    }
    final rows = await (await _db).query('questions',
        where: clauses.isEmpty ? null : clauses.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'created_at DESC');
    return rows.map(QuestionRecord.fromMap).toList();
  }

  Future<List<QuestionRecord>> selectQuiz({
    required int count,
    String? subject,
    String? topic,
    Random? random,
    bool revisionOnly = false,
  }) async {
    final questions = await listQuestions(
        subject: subject, topic: topic, status: QuestionReviewStatus.validated);
    final attempts = await (await _db).rawQuery('''
      SELECT question_id, MAX(CASE WHEN is_correct = 0 THEN 1 ELSE 0 END) AS was_incorrect
      FROM question_attempts GROUP BY question_id
    ''');
    final attempted = attempts.map((r) => r['question_id'] as String).toSet();
    final incorrect = attempts
        .where((r) => r['was_incorrect'] == 1)
        .map((r) => r['question_id'] as String)
        .toSet();
    final pool = revisionOnly
        ? questions.where((q) => incorrect.contains(q.id)).toList()
        : questions;
    return _selector.select(
        available: pool,
        attemptedIds: attempted,
        incorrectIds: incorrect,
        count: count,
        random: random,
        subject: subject,
        topic: topic);
  }

  Future<void> recordAttempt({
    required String questionId,
    required int selectedOption,
    required bool isCorrect,
    String quizMode = 'practice',
  }) async {
    await (await _db).insert('question_attempts', {
      'question_id': questionId,
      'selected_option': selectedOption,
      'is_correct': isCorrect ? 1 : 0,
      'attempted_at': DateTime.now().millisecondsSinceEpoch,
      'quiz_mode': quizMode,
    });
  }

  Future<void> setBookmarked(String questionId, bool value) async {
    final db = await _db;
    if (value) {
      await db.insert(
          'question_bookmarks',
          {
            'question_id': questionId,
            'created_at': DateTime.now().millisecondsSinceEpoch,
          },
          conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await db.delete('question_bookmarks',
          where: 'question_id = ?', whereArgs: [questionId]);
    }
  }

  Future<Set<String>> bookmarkedIds() async {
    final rows =
        await (await _db).query('question_bookmarks', columns: ['question_id']);
    return rows.map((r) => r['question_id'] as String).toSet();
  }

  Future<Map<String, int>> dashboardCounts() async {
    final db = await _db;
    Future<int> count(String sql) async =>
        Sqflite.firstIntValue(await db.rawQuery(sql)) ?? 0;
    final result = <String, int>{
      'total': await count('SELECT COUNT(*) FROM questions'),
      'validated': await count(
          "SELECT COUNT(*) FROM questions WHERE review_status = 'validated'"),
      'pending': await count(
          "SELECT COUNT(*) FROM questions WHERE review_status IN ('pendingReview','flagged')"),
      'newlyAdded': await count(
          'SELECT COUNT(*) FROM questions WHERE created_at >= ${DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch}'),
      'uploadedNotes': await count(
          "SELECT COUNT(*) FROM questions WHERE source_type = 'uploadedNotes'"),
      'aiGenerated': await count(
          "SELECT COUNT(*) FROM questions WHERE source_type = 'aiGenerated'"),
      'internetResearch': await count(
          "SELECT COUNT(*) FROM questions WHERE source_type = 'internetResearch'"),
      'authenticPyq': await count(
          "SELECT COUNT(*) FROM questions WHERE source_type = 'authenticPyq'"),
      'attempted': await count(
          'SELECT COUNT(DISTINCT question_id) FROM question_attempts'),
      'correct': await count(
          'SELECT COUNT(*) FROM question_attempts WHERE is_correct = 1'),
      'incorrect': await count(
          'SELECT COUNT(*) FROM question_attempts WHERE is_correct = 0'),
    };
    final rows = await db.rawQuery(
        'SELECT source_type, COUNT(*) AS total FROM questions GROUP BY source_type');
    for (final row in rows) {
      result[row['source_type'] as String] = row['total'] as int;
    }
    result['unattempted'] = (result['validated']! - result['attempted']!)
        .clamp(0, result['validated']!);
    return result;
  }

  Future<Map<String, int>> topicAvailability() async {
    final rows = await (await _db).rawQuery('''
      SELECT subject, topic, COUNT(*) AS available FROM questions
      WHERE review_status = 'validated' GROUP BY subject, topic ORDER BY subject, topic
    ''');
    return {
      for (final row in rows)
        '${row['subject']}::${row['topic']}': row['available'] as int
    };
  }

  Future<void> updateReviewStatus(
      String questionId, QuestionReviewStatus status,
      {String note = ''}) async {
    await (await _db).update(
        'questions',
        {
          'review_status': status.name,
          'review_note': note,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [questionId]);
  }

  Future<void> saveGenerationJob({
    required String id,
    required QuestionSourceType sourceType,
    required String sourceReference,
    required String subject,
    required String topic,
    required String status,
    int requestedCount = 0,
    int acceptedCount = 0,
    String errorMessage = '',
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (await _db).insert(
        'question_generation_jobs',
        {
          'id': id,
          'source_type': sourceType.name,
          'source_reference': sourceReference,
          'subject': subject,
          'topic': topic,
          'status': status,
          'requested_count': requestedCount,
          'accepted_count': acceptedCount,
          'error_message': errorMessage,
          'created_at': now,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> close() => _provider.close();
}
