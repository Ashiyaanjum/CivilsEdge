import 'syllabus_node.dart';

/// Validation and stable identifier helpers for a syllabus tree.
abstract final class SyllabusTaxonomy {
  /// Produces a deterministic identifier for a node under its parent.
  ///
  /// Callers should preserve the resulting ID once published. Renaming a node
  /// should update its display name, not silently replace its identifier.
  static String createId({
    required SyllabusNodeType type,
    required String parentId,
    required String name,
  }) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Must contain letters or numbers.');
    }
    final parent = parentId
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (parent.isEmpty) {
      throw ArgumentError.value(parentId, 'parentId', 'Must not be empty.');
    }
    return '${type.name}/$parent/$slug';
  }

  /// Returns validation issues without changing the supplied hierarchy.
  static List<String> validate(Iterable<SyllabusNode> source) {
    final nodes = source.toList(growable: false);
    final issues = <String>[];
    final byId = <String, SyllabusNode>{};

    for (final node in nodes) {
      if (node.id.trim().isEmpty) issues.add('Syllabus node ID is empty.');
      if (node.name.trim().isEmpty) issues.add('Syllabus node name is empty: ${node.id}.');
      if (node.examTrack.trim().isEmpty) issues.add('Exam track is missing: ${node.id}.');
      if (byId.containsKey(node.id)) {
        issues.add('Duplicate syllabus node ID: ${node.id}.');
      } else {
        byId[node.id] = node;
      }
    }

    for (final node in nodes) {
      if (node.type == SyllabusNodeType.exam) {
        if (node.parentId != null) {
          issues.add('Exam node must not have a parent: ${node.id}.');
        }
        continue;
      }
      final parentId = node.parentId;
      final parent = parentId == null ? null : byId[parentId];
      if (parent == null) {
        issues.add('Missing parent "$parentId" for ${node.id}.');
        continue;
      }
      if (parent.type.index != node.type.index - 1) {
        issues.add('Invalid parent type for ${node.id}.');
      }
      if (parent.examTrack != node.examTrack) {
        issues.add('Exam track mismatch for ${node.id}.');
      }
    }

    return List.unmodifiable(issues);
  }
}

/// Coverage of approved, distinct questions for one syllabus topic.
class TopicQuestionCoverage {
  const TopicQuestionCoverage({
    required this.topicId,
    required this.validatedQuestionCount,
    this.targetCount = 50,
  })  : assert(validatedQuestionCount >= 0),
        assert(targetCount > 0);

  final String topicId;
  final int validatedQuestionCount;
  final int targetCount;

  int get remaining => (targetCount - validatedQuestionCount).clamp(0, targetCount).toInt();
  bool get targetMet => validatedQuestionCount >= targetCount;
  double get completionRatio =>
      (validatedQuestionCount / targetCount).clamp(0.0, 1.0).toDouble();
}
