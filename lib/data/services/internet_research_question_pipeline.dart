import 'package:http/http.dart' as http;
import '../models/question_record.dart';
import 'question_bank_repository.dart';
import 'question_generation_service.dart';

/// Fetches a user-selected public source and creates evidence-grounded drafts.
/// Only HTTPS pages are accepted; the original URL and supplied date are stored.
class InternetResearchQuestionPipeline {
  InternetResearchQuestionPipeline({
    required QuestionBankRepository repository,
    required QuestionGenerationService generator,
    http.Client? client,
  })  : _repository = repository,
        _generator = generator,
        _client = client ?? http.Client();

  final QuestionBankRepository _repository;
  final QuestionGenerationService _generator;
  final http.Client _client;

  Future<QuestionInsertResult> generateFromUrl({
    required String url,
    required String subject,
    required String topic,
    required String sourceTitle,
    required String sourceDate,
    QuestionSourceType sourceType = QuestionSourceType.internetResearch,
    int count = 10,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ArgumentError('Enter a valid HTTPS source URL.');
    }
    final response = await _client.get(uri, headers: {
      'User-Agent': 'UPSCQuizMaster/1.3 research-reader'
    }).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200)
      throw Exception('Source returned HTTP ${response.statusCode}.');
    if (response.bodyBytes.length > 2 * 1024 * 1024) {
      throw StateError('Source is larger than the 2 MB text research limit.');
    }
    var text = response.body
        .replaceAll(
            RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), ' ')
        .replaceAll(
            RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), ' ')
        .replaceAll(
            RegExp(r'<(br|/p|/div|/li|/h[1-6])[^>]*>', caseSensitive: false),
            '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.length < 300) {
      throw StateError(
          'The page did not contain enough extractable text. PDF and image OCR are not supported by this reader.');
    }
    if (sourceTitle.trim().isEmpty) {
      throw ArgumentError(
          'Provide a source title so the generated questions can be attributed.');
    }
    final jobId = 'web-job-${DateTime.now().microsecondsSinceEpoch}';
    await _repository.saveGenerationJob(
      id: jobId,
      sourceType: sourceType,
      sourceReference: uri.toString(),
      subject: subject,
      topic: topic,
      status: 'running',
      requestedCount: count,
    );
    try {
      final drafts = await _generator.generate(
        subject: subject,
        topic: topic,
        evidenceText:
            text.substring(0, text.length > 30000 ? 30000 : text.length),
        sourceTitle: sourceTitle,
        sourceReference: uri.toString(),
        sourceDate: sourceDate,
        sourceType: sourceType,
        count: count,
      );
      final result = await _repository.insertBatch(drafts);
      await _repository.saveGenerationJob(
        id: jobId,
        sourceType: sourceType,
        sourceReference: uri.toString(),
        subject: subject,
        topic: topic,
        status: 'completed',
        requestedCount: count,
        acceptedCount: result.inserted,
      );
      return result;
    } catch (error) {
      await _repository.saveGenerationJob(
        id: jobId,
        sourceType: QuestionSourceType.internetResearch,
        sourceReference: uri.toString(),
        subject: subject,
        topic: topic,
        status: 'failed',
        requestedCount: count,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }

  void close() => _client.close();
}
