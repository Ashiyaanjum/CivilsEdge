import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Versioned local store for question content, attempts, bookmarks and jobs.
class QuestionBankDatabase {
  static const databaseName = 'upsc_question_bank.db';
  static const databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    _database = await openDatabase(
      path.join(root, databaseName),
      version: databaseVersion,
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    return _database!;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''CREATE TABLE questions (
      id TEXT PRIMARY KEY, subject TEXT NOT NULL, topic TEXT NOT NULL,
      subtopic TEXT NOT NULL DEFAULT '', prompt TEXT NOT NULL,
      options_json TEXT NOT NULL, correct_option INTEGER NOT NULL,
      explanation TEXT NOT NULL, source_type TEXT NOT NULL,
      difficulty TEXT NOT NULL, format TEXT NOT NULL,
      source_title TEXT NOT NULL DEFAULT '', source_reference TEXT NOT NULL DEFAULT '',
      exam_year INTEGER, paper TEXT NOT NULL DEFAULT '', source_date TEXT,
      review_status TEXT NOT NULL, review_note TEXT NOT NULL DEFAULT '',
      created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)''');
    await db.execute(
        'CREATE INDEX idx_questions_topic ON questions(subject, topic)');
    await db.execute(
        'CREATE INDEX idx_questions_status ON questions(review_status)');
    await db
        .execute('CREATE INDEX idx_questions_source ON questions(source_type)');
    await db.execute('''CREATE TABLE question_attempts (
      id INTEGER PRIMARY KEY AUTOINCREMENT, question_id TEXT NOT NULL,
      selected_option INTEGER NOT NULL, is_correct INTEGER NOT NULL,
      attempted_at INTEGER NOT NULL, quiz_mode TEXT NOT NULL,
      FOREIGN KEY(question_id) REFERENCES questions(id) ON DELETE CASCADE)''');
    await db.execute(
        'CREATE INDEX idx_attempts_question ON question_attempts(question_id)');
    await db.execute('''CREATE TABLE question_bookmarks (
      question_id TEXT PRIMARY KEY, created_at INTEGER NOT NULL,
      FOREIGN KEY(question_id) REFERENCES questions(id) ON DELETE CASCADE)''');
    await db.execute('''CREATE TABLE question_generation_jobs (
      id TEXT PRIMARY KEY, source_type TEXT NOT NULL, source_reference TEXT NOT NULL,
      subject TEXT NOT NULL DEFAULT '', topic TEXT NOT NULL DEFAULT '',
      status TEXT NOT NULL, requested_count INTEGER NOT NULL DEFAULT 0,
      accepted_count INTEGER NOT NULL DEFAULT 0, error_message TEXT NOT NULL DEFAULT '',
      created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)''');
    await db.execute('''CREATE TABLE topics (
      id TEXT PRIMARY KEY, subject TEXT NOT NULL, name TEXT NOT NULL,
      parent_topic_id TEXT, created_at INTEGER NOT NULL, UNIQUE(subject, name))''');
  }

  /// Additive-only migrations preserve every existing question and attempt.
  Future<void> _upgradeSchema(
      Database db, int oldVersion, int newVersion) async {
    // Future schema versions must add tables/columns here without dropping data.
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
