import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/question_bank_repository.dart';
import '../../data/services/question_generation_service.dart';
import '../../data/services/note_question_pipeline.dart';

/// Metadata for a study file copied into the application's private directory.
class NoteFile {
  NoteFile(
      {required this.name,
      required this.path,
      required this.size,
      required this.addedAt});

  final String name;
  final String path;
  final int size;
  final int addedAt;

  Map<String, dynamic> toJson() =>
      {'name': name, 'path': path, 'size': size, 'addedAt': addedAt};

  factory NoteFile.fromJson(Map<String, dynamic> json) => NoteFile(
        name: json['name'] as String,
        path: json['path'] as String,
        size: json['size'] as int? ?? 0,
        addedAt: json['addedAt'] as int? ?? 0,
      );
}

/// Provides local import, open and delete actions for personal study material.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const storageKey = 'upsc_notes_v1';
  final List<NoteFile> files = [];
  bool loading = true;
  bool generating = false;
  String? message;
  final questionRepository = QuestionBankRepository();
  final questionGenerator = QuestionGenerationService();

  @override
  void initState() {
    super.initState();
    loadFiles();
  }

  /// Restores the saved file index and ignores entries whose file was removed.
  @override
  void dispose() {
    questionRepository.close();
    questionGenerator.close();
    super.dispose();
  }

  Future<void> _generateQuestions(NoteFile note) async {
    final subjectController = TextEditingController();
    final topicController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Generate questions from note'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Source: ${note.name}',
              maxLines: 2, overflow: TextOverflow.ellipsis),
          TextField(
              controller: subjectController,
              decoration: const InputDecoration(labelText: 'Subject')),
          TextField(
              controller: topicController,
              decoration: const InputDecoration(labelText: 'Topic / chapter')),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
                'Generated questions are saved as drafts for review, not published automatically.',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Generate')),
        ],
      ),
    );
    final subject = subjectController.text.trim();
    final topic = topicController.text.trim();
    subjectController.dispose();
    topicController.dispose();
    if (confirmed != true || subject.isEmpty || topic.isEmpty) return;
    setState(() {
      generating = true;
      message = 'Generating evidence-based question drafts...';
    });
    try {
      final pipeline = NoteQuestionPipeline(
          repository: questionRepository, generator: questionGenerator);
      final result = await pipeline.generateFromNote(
          filePath: note.path,
          fileName: note.name,
          subject: subject,
          topic: topic,
          count: 10);
      if (mounted)
        setState(() {
          generating = false;
          message =
              '${result.inserted} question draft(s) saved for editorial review; ${result.duplicates} duplicate(s) skipped.';
        });
    } catch (exception) {
      if (mounted)
        setState(() {
          generating = false;
          message = 'Could not generate questions: $exception';
        });
    }
  }

  Future<void> loadFiles() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final storedFiles = preferences.getStringList(storageKey) ?? [];
      final restoredFiles = <NoteFile>[];

      for (final entry in storedFiles) {
        try {
          final decoded = jsonDecode(entry);
          if (decoded is! Map<String, dynamic>) continue;
          final note = NoteFile.fromJson(decoded);
          if (await File(note.path).exists()) restoredFiles.add(note);
        } catch (_) {
          // Skip malformed metadata rather than preventing the notes screen from opening.
        }
      }

      if (!mounted) return;
      setState(() {
        files
          ..clear()
          ..addAll(restoredFiles);
        loading = false;
      });
    } catch (exception) {
      if (!mounted) return;
      setState(() {
        loading = false;
        message = 'Could not load saved notes: $exception';
      });
    }
  }

  Future<void> saveFiles() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
        storageKey, files.map((file) => jsonEncode(file.toJson())).toList());
  }

  /// Copies selected files into app-private storage so their paths remain stable.
  Future<void> pickFiles() async {
    setState(() => message = null);
    try {
      final selection = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'docx',
          'pptx',
          'txt',
          'md',
          'csv',
          'jpg',
          'jpeg',
          'png'
        ],
      );
      if (selection == null) return;

      final documentsDirectory = await getApplicationDocumentsDirectory();
      final notesDirectory =
          Directory('${documentsDirectory.path}/study_notes');
      if (!await notesDirectory.exists())
        await notesDirectory.create(recursive: true);

      var importedCount = 0;
      for (final selectedFile in selection.files) {
        final sourcePath = selectedFile.path;
        if (sourcePath == null) continue;

        final safeName =
            selectedFile.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
        final destination = File(
            '${notesDirectory.path}/${DateTime.now().microsecondsSinceEpoch}_$safeName');
        await File(sourcePath).copy(destination.path);
        files.insert(
            0,
            NoteFile(
              name: selectedFile.name,
              path: destination.path,
              size: selectedFile.size,
              addedAt: DateTime.now().millisecondsSinceEpoch,
            ));
        importedCount++;
      }

      await saveFiles();
      if (mounted)
        setState(
            () => message = '$importedCount file(s) saved on this device.');
    } catch (exception) {
      if (mounted)
        setState(() => message = 'Could not import files: $exception');
    }
  }

  Future<void> deleteFile(NoteFile note) async {
    try {
      final file = File(note.path);
      if (await file.exists()) await file.delete();
      files.remove(note);
      await saveFiles();
      if (mounted) setState(() => message = 'Note deleted from this device.');
    } catch (exception) {
      if (mounted) {
        setState(() => message = 'Could not delete note: $exception');
      }
    }
  }

  String sizeLabel(int bytes) => bytes < 1048576
      ? '${(bytes / 1024).ceil()} KB'
      : '${(bytes / 1048576).toStringAsFixed(1)} MB';

  IconData fileIcon(String name) {
    final extension = name.split('.').last.toLowerCase();
    if (extension == 'pdf') return Icons.picture_as_pdf;
    if (['jpg', 'jpeg', 'png'].contains(extension)) return Icons.image_outlined;
    if (extension == 'pptx') return Icons.slideshow;
    if (extension == 'docx') return Icons.description_outlined;
    return Icons.text_snippet_outlined;
  }

  Future<void> openFile(NoteFile note) async {
    final result = await OpenFilex.open(note.path);
    if (mounted && result.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open file: ${result.message}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(children: [
          const Expanded(
              child: Text('My notes',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
          FilledButton.icon(
              onPressed: pickFiles,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload')),
        ]),
        const SizedBox(height: 6),
        const Text(
            'Add study material. Files are copied into this app’s private storage on your phone.',
            style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 14),
        Card(
            child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(children: [
                  Icon(Icons.folder_copy_outlined),
                  SizedBox(width: 8),
                  Text('Supported formats',
                      style: TextStyle(fontWeight: FontWeight.bold))
                ]),
                SizedBox(height: 8),
                Text('PDF · DOCX · PPTX · TXT · MD · CSV · JPG · JPEG · PNG'),
                SizedBox(height: 6),
                Text(
                    'Selectable text can be extracted from PDF, DOCX, PPTX, TXT, MD and CSV files for AI question drafts. Scanned-document and image OCR are not active yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
        )),
        if (message != null)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child:
                  Text(message!, style: const TextStyle(color: Colors.green))),
        if (generating) const LinearProgressIndicator(),
        const SizedBox(height: 8),
        Text('Saved files (${files.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        if (files.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
                child: Column(children: [
              Icon(Icons.note_add_outlined, size: 42, color: Colors.grey),
              SizedBox(height: 8),
              Text('No notes uploaded yet'),
              Text('Tap Upload to add your first file.',
                  style: TextStyle(color: Colors.grey)),
            ])),
          ),
        ...files.map((note) => Card(
                child: ListTile(
              leading: Icon(fileIcon(note.name)),
              title:
                  Text(note.name, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                  '${sizeLabel(note.size)} · ${DateTime.fromMillisecondsSinceEpoch(note.addedAt).toLocal().toString().split('.').first}'),
              onTap: () => openFile(note),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'Generate questions from this note',
                  icon: const Icon(Icons.auto_awesome_outlined),
                  onPressed: generating ? null : () => _generateQuestions(note),
                ),
                IconButton(
                    tooltip: 'Delete note',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => deleteFile(note)),
              ]),
            ))),
        const SizedBox(height: 10),
        OutlinedButton.icon(
            onPressed: pickFiles,
            icon: const Icon(Icons.add),
            label: const Text('Upload more notes')),
      ],
    );
  }
}
