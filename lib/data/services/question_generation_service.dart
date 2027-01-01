import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question_record.dart';

/// Provider settings are supplied at build time, never committed as secrets.
class QuestionAiSettings {
  const QuestionAiSettings({
    this.baseUrl = const String.fromEnvironment('QUESTION_AI_BASE_URL',
        defaultValue: 'http://10.0.2.2:11434/v1'),
    this.apiKey = const String.fromEnvironment('QUESTION_AI_API_KEY'),
    this.model = const String.fromEnvironment('QUESTION_AI_MODEL',
        defaultValue: 'qwen2.5:7b'),
  });
  final String baseUrl, apiKey, model;
  bool get isConfigured => baseUrl.trim().isNotEmpty && model.trim().isNotEmpty;
}

/// OpenAI-compatible generator; Ollama can provide a local, no-subscription endpoint.
class QuestionGenerationService {
  QuestionGenerationService(
      {QuestionAiSettings settings = const QuestionAiSettings(),
      http.Client? client})
      : _settings = settings,
        _client = client ?? http.Client();
  final QuestionAiSettings _settings;
  final http.Client _client;
  bool get isConfigured => _settings.isConfigured;

  Future<List<QuestionRecord>> generate({
    required String subject,
    required String topic,
    required String evidenceText,
    required String sourceTitle,
    required String sourceReference,
    String? sourceDate,
    required QuestionSourceType sourceType,
    int count = 10,
    QuestionDifficulty difficulty = QuestionDifficulty.moderate,
  }) async {
    if (!isConfigured)
      throw StateError(
          'Configure QUESTION_AI_BASE_URL and QUESTION_AI_MODEL first.');
    if (evidenceText.trim().length < 100)
      throw ArgumentError('At least 100 characters of evidence are required.');
    final prompt = '''
Create up to ${count.clamp(1, 50)} original UPSC Prelims questions.
Subject: $subject. Topic: $topic. Difficulty: ${difficulty.name}.
Use ONLY the supplied evidence. Do not invent facts, dates or answer keys.
Vary conceptual, statement-based, analytical, application, assertion-reason,
matching and chronology formats when supported by evidence.
Return ONLY a JSON array with objects containing prompt, options (four strings),
correctOption (zero-based integer), explanation and format.
If evidence cannot support reliable questions, return fewer rather than guessing.
EVIDENCE:
$evidenceText
''';
    final base = _settings.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final response = await _client
        .post(Uri.parse('$base/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              if (_settings.apiKey.isNotEmpty)
                'Authorization': 'Bearer ${_settings.apiKey}',
            },
            body: jsonEncode({
              'model': _settings.model,
              'temperature': 0.35,
              'messages': [
                {
                  'role': 'system',
                  'content':
                      'You write careful evidence-grounded UPSC questions.'
                },
                {'role': 'user', 'content': prompt},
              ],
            }))
        .timeout(const Duration(seconds: 120));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Question AI returned HTTP ${response.statusCode}.');
    }
    final envelope = jsonDecode(response.body);
    final choices = envelope is Map ? envelope['choices'] : null;
    final first = choices is List && choices.isNotEmpty ? choices.first : null;
    final message = first is Map ? first['message'] : null;
    final raw = message is Map ? message['content'] : null;
    if (raw is! String)
      throw const FormatException('AI response has no message content.');
    final decoded = jsonDecode(raw.trim());
    if (decoded is! List)
      throw const FormatException('AI response must be a JSON array.');
    final now = DateTime.now().millisecondsSinceEpoch;
    final drafts = <QuestionRecord>[];
    for (var i = 0; i < decoded.length; i++) {
      final row = decoded[i];
      if (row is! Map ||
          row['prompt'] is! String ||
          row['options'] is! List ||
          row['correctOption'] is! int ||
          row['explanation'] is! String) continue;
      final options = (row['options'] as List).whereType<String>().toList();
      final answer = row['correctOption'] as int;
      if (options.length != 4 || answer < 0 || answer >= options.length)
        continue;
      final formatName = row['format']?.toString();
      var format = QuestionFormat.singleCorrect;
      for (final candidate in QuestionFormat.values) {
        if (candidate.name == formatName) {
          format = candidate;
          break;
        }
      }
      drafts.add(QuestionRecord(
        id: 'draft-ai-${now}-${i + 1}',
        subject: subject,
        topic: topic,
        prompt: row['prompt'] as String,
        options: options,
        correctOption: answer,
        explanation: row['explanation'] as String,
        sourceType: sourceType,
        difficulty: difficulty,
        format: format,
        sourceTitle: sourceTitle,
        sourceReference: sourceReference,
        sourceDate: sourceDate,
        reviewStatus: QuestionReviewStatus.pendingReview,
        reviewNote:
            'AI draft: verify every statement and answer against cited evidence before activation.',
        createdAt: now,
        updatedAt: now,
      ));
    }
    return drafts;
  }

  void close() => _client.close();
}
