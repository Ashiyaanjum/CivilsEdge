import 'dart:io';
import '../models/question_record.dart';
import 'question_bank_repository.dart';
import 'question_generation_service.dart';

class NoteExtractionResult {
  const NoteExtractionResult({required this.text, required this.supported, required this.message});
  final String text;
  final bool supported;
  final String message;
}

/// Plain-text notes are extractable. Binary PDF/Office/image extraction is
/// explicitly reported as unavailable rather than silently treated as text.
class NoteQuestionPipeline {
  NoteQuestionPipeline({required QuestionBankRepository repository, required QuestionGenerationService generator})
      : _repository = repository, _generator = generator;
  final QuestionBankRepository _repository;
  final QuestionGenerationService _generator;

  Future<NoteExtractionResult> extract(String filePath) async {
    final extension = filePath.split('.').last.toLowerCase();
    if (!['txt', 'md', 'csv'].contains(extension)) {
      return const NoteExtractionResult(text: '', supported: false,
        message: 'File is saved in My Notes, but PDF, DOCX, PPTX and image text extraction is not configured yet.');
    }
    final text = await File(filePath).readAsString();
    if (text.trim().length < 100) {
      return const NoteExtractionResult(text: '', supported: false,
        message: 'There is not enough readable text to create evidence-based questions.');
    }
    return NoteExtractionResult(text: text, supported: true, message: 'Text extracted.');
  }

  Future<QuestionInsertResult> generateFromNote({
    required String filePath, required String fileName,
    required String subject, required String topic, int count = 10,
  }) async {
    final extracted = await extract(filePath);
    if (!extracted.supported) throw StateError(extracted.message);
    final jobId = 'note-job-${DateTime.now().microsecondsSinceEpoch}';
    await _repository.saveGenerationJob(
      id: jobId, sourceType: QuestionSourceType.uploadedNotes,
      sourceReference: 'note://$fileName', subject: subject, topic: topic,
      status: 'running', requestedCount: count,
    );
    try {
      final drafts = await _generator.generate(
        subject: subject, topic: topic, evidenceText: extracted.text,
        sourceTitle: 'Uploaded note: $fileName',
        sourceReference: 'note://$fileName',
        sourceType: QuestionSourceType.uploadedNotes, count: count,
      );
      final result = await _repository.insertBatch(drafts);
      await _repository.saveGenerationJob(
        id: jobId, sourceType: QuestionSourceType.uploadedNotes,
        sourceReference: 'note://$fileName', subject: subject, topic: topic,
        status: 'completed', requestedCount: count, acceptedCount: result.inserted,
      );
      return result;
    } catch (error) {
      await _repository.saveGenerationJob(
        id: jobId, sourceType: QuestionSourceType.uploadedNotes,
        sourceReference: 'note://$fileName', subject: subject, topic: topic,
        status: 'failed', requestedCount: count, errorMessage: error.toString(),
      );
      rethrow;
    }
  }
}
