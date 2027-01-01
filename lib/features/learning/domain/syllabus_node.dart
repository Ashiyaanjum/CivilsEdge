/// Stable, source-attributed node in an exam syllabus hierarchy.
///
/// Nodes describe the syllabus only. They do not imply that learning material
/// or questions have been authored for the node.
enum SyllabusNodeType { exam, paper, subject, topic, subtopic }

class SyllabusNode {
  const SyllabusNode({
    required this.id,
    required this.type,
    required this.name,
    required this.examTrack,
    this.parentId,
    this.paperCode = '',
    this.languageCode = 'en',
    this.sourceReference = '',
    this.updatedAt = 0,
  });

  final String id;
  final SyllabusNodeType type;
  final String name;
  final String examTrack;
  final String? parentId;
  final String paperCode;
  final String languageCode;
  final String sourceReference;
  final int updatedAt;

  bool get hasSource => sourceReference.trim().isNotEmpty;
}
