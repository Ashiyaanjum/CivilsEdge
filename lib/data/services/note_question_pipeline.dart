import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:xml/xml.dart';
import '../models/question_record.dart';
import 'question_bank_repository.dart';
import 'question_generation_service.dart';

class NoteExtractionResult {
  const NoteExtractionResult(
      {required this.text, required this.supported, required this.message});
  final String text;
  final bool supported;
  final String message;
}

/// Extracts text from common study documents. Scanned PDFs and images still
/// require OCR and are reported rather than sent as empty evidence.
class NoteQuestionPipeline {
  NoteQuestionPipeline(
      {required QuestionBankRepository repository,
      required QuestionGenerationService generator})
      : _repository = repository,
        _generator = generator;
  final QuestionBankRepository _repository;
  final QuestionGenerationService _generator;

  Future<NoteExtractionResult> extract(String filePath) async {
    final file = File(filePath);
    if (!await file.exists())
      throw FileSystemException('Study note not found', filePath);
    final extension = filePath.split('.').last.toLowerCase();
    String text;
    switch (extension) {
      case 'txt':
      case 'md':
      case 'csv':
        text = await file.readAsString();
        break;
      case 'pdf':
        text = await ReadPdfText.getPDFtext(filePath);
        break;
      case 'docx':
        text = await _extractOfficeXml(file, 'word/document.xml', 't');
        break;
      case 'pptx':
        text = await _extractPresentation(file);
        break;
      default:
        return const NoteExtractionResult(
          text: '',
          supported: false,
          message:
              'This file format is stored in My Notes, but text extraction is not supported.',
        );
    }
    final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.length < 100) {
      return const NoteExtractionResult(
        text: '',
        supported: false,
        message:
            'No substantial selectable text was found. Scanned/image-only PDFs and photographs need OCR.',
      );
    }
    return NoteExtractionResult(
        text: cleaned, supported: true, message: 'Document text extracted.');
  }

  Future<String> _extractOfficeXml(
      File file, String entryName, String textElement) async {
    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final entry = archive.findFile(entryName);
    if (entry == null)
      throw const FormatException(
          'The Office document is missing its main text part.');
    final xml = XmlDocument.parse(utf8.decode(entry.content as List<int>));
    return xml
        .findAllElements(textElement)
        .map((node) => node.innerText)
        .join(' ');
  }

  Future<String> _extractPresentation(File file) async {
    final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    final slideEntries = archive.files
        .where((entry) =>
            RegExp(r'^ppt/slides/slide\d+\.xml$').hasMatch(entry.name))
        .toList()
      ..sort((a, b) => _slideNumber(a.name).compareTo(_slideNumber(b.name)));
    final text = <String>[];
    for (final entry in slideEntries) {
      final xml = XmlDocument.parse(utf8.decode(entry.content as List<int>));
      text.addAll(xml.findAllElements('t').map((node) => node.innerText));
    }
    return text.join(' ');
  }

  int _slideNumber(String path) =>
      int.tryParse(
          RegExp(r'slide(\d+)\.xml$').firstMatch(path)?.group(1) ?? '') ??
      0;

  Future<QuestionInsertResult> generateFromNote({
    required String filePath,
    required String fileName,
    required String subject,
    required String topic,
    int count = 10,
  }) async {
    final extracted = await extract(filePath);
    if (!extracted.supported) throw StateError(extracted.message);
    final jobId = 'note-job-${DateTime.now().microsecondsSinceEpoch}';
    await _repository.saveGenerationJob(
      id: jobId,
      sourceType: QuestionSourceType.uploadedNotes,
      sourceReference: 'note://$fileName',
      subject: subject,
      topic: topic,
      status: 'running',
      requestedCount: count,
    );
    try {
      final drafts = await _generator.generate(
        subject: subject,
        topic: topic,
        evidenceText: extracted.text,
        sourceTitle: 'Uploaded note: $fileName',
        sourceReference: 'note://$fileName',
        sourceType: QuestionSourceType.uploadedNotes,
        count: count,
      );
      final result = await _repository.insertBatch(drafts);
      await _repository.saveGenerationJob(
        id: jobId,
        sourceType: QuestionSourceType.uploadedNotes,
        sourceReference: 'note://$fileName',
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
        sourceType: QuestionSourceType.uploadedNotes,
        sourceReference: 'note://$fileName',
        subject: subject,
        topic: topic,
        status: 'failed',
        requestedCount: count,
        errorMessage: error.toString(),
      );
      rethrow;
    }
  }
}
