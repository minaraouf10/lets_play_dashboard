import 'package:equatable/equatable.dart';

/// Mastery state of a single Arabic letter in the alphabet grid.
class LetterMastery extends Equatable {
  const LetterMastery({
    required this.letter,
    required this.isMastered,
    this.masteryPercent,
  });

  /// The Arabic glyph, e.g. `ا`.
  final String letter;

  /// Whether the cohort has unlocked and mastered this letter.
  final bool isMastered;

  /// Average mastery score for this letter, 0–100. Null while locked.
  final double? masteryPercent;

  @override
  List<Object?> get props => <Object?>[letter, isMastered, masteryPercent];
}

/// Average end-of-letter quiz score, used by the assessment bar chart.
class AssessmentScore extends Equatable {
  const AssessmentScore({
    required this.letter,
    required this.score,
  });

  /// The Arabic glyph the quiz covers.
  final String letter;

  /// Average score out of 100.
  final double score;

  @override
  List<Object?> get props => <Object?>[letter, score];
}
