/// Official-format scoring policy for UPSC Civil Services Preliminary papers.
///
/// This class models scoring only. It does not imply that the app's question
/// bank is a complete or official UPSC paper.
enum PrelimsPaper { generalStudiesI, csat }

class PrelimsExamPolicy {
  const PrelimsExamPolicy({
    required this.paper,
    required this.questionCount,
    required this.maximumMarks,
    required this.duration,
    required this.marksPerCorrect,
    required this.negativeMarksPerWrong,
    this.qualifyingPercentage,
  });

  final PrelimsPaper paper;
  final int questionCount;
  final int maximumMarks;
  final Duration duration;
  final double marksPerCorrect;
  final double negativeMarksPerWrong;
  final double? qualifyingPercentage;

  double get qualifyingMarks => qualifyingPercentage == null
      ? 0
      : maximumMarks * qualifyingPercentage! / 100;

  static const generalStudiesI = PrelimsExamPolicy(
    paper: PrelimsPaper.generalStudiesI,
    questionCount: 100,
    maximumMarks: 200,
    duration: Duration(minutes: 120),
    marksPerCorrect: 2,
    negativeMarksPerWrong: 2 / 3,
  );

  static const csat = PrelimsExamPolicy(
    paper: PrelimsPaper.csat,
    questionCount: 80,
    maximumMarks: 200,
    duration: Duration(minutes: 120),
    marksPerCorrect: 2.5,
    negativeMarksPerWrong: 5 / 6,
    qualifyingPercentage: 33,
  );

  PrelimsScore score({
    required int correct,
    required int wrong,
    required int unanswered,
  }) {
    if (correct < 0 || wrong < 0 || unanswered < 0) {
      throw ArgumentError('Question counts cannot be negative.');
    }
    if (correct + wrong + unanswered != questionCount) {
      throw ArgumentError(
          'Answered and unanswered counts must total $questionCount.');
    }

    final raw = correct * marksPerCorrect - wrong * negativeMarksPerWrong;
    final score = raw.clamp(0, maximumMarks).toDouble();
    final percentage = score / maximumMarks * 100;
    return PrelimsScore(
      correct: correct,
      wrong: wrong,
      unanswered: unanswered,
      positiveMarks: correct * marksPerCorrect,
      penaltyMarks: wrong * negativeMarksPerWrong,
      score: score,
      maximumMarks: maximumMarks,
      percentage: percentage,
      qualifyingMarks: qualifyingMarks,
      qualified: qualifyingPercentage == null || score >= qualifyingMarks,
    );
  }
}

class PrelimsScore {
  const PrelimsScore({
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.positiveMarks,
    required this.penaltyMarks,
    required this.score,
    required this.maximumMarks,
    required this.percentage,
    required this.qualifyingMarks,
    required this.qualified,
  });

  final int correct;
  final int wrong;
  final int unanswered;
  final double positiveMarks;
  final double penaltyMarks;
  final double score;
  final int maximumMarks;
  final double percentage;
  final double qualifyingMarks;
  final bool qualified;
}
