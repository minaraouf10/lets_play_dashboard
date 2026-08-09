import '../../domain/entities/letter_mastery.dart';

/// Firestore/JSON representation of a [LetterMastery].
class LetterMasteryModel extends LetterMastery {
  const LetterMasteryModel({
    required super.letter,
    required super.isMastered,
    super.masteryPercent,
  });

  factory LetterMasteryModel.fromJson(Map<String, dynamic> json) {
    return LetterMasteryModel(
      letter: json['letter'] as String? ?? '',
      isMastered: json['isMastered'] as bool? ?? false,
      masteryPercent: (json['masteryPercent'] as num?)?.toDouble(),
    );
  }

  factory LetterMasteryModel.fromEntity(LetterMastery entity) {
    return LetterMasteryModel(
      letter: entity.letter,
      isMastered: entity.isMastered,
      masteryPercent: entity.masteryPercent,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'letter': letter,
        'isMastered': isMastered,
        'masteryPercent': masteryPercent,
      };
}

/// Firestore/JSON representation of an [AssessmentScore].
class AssessmentScoreModel extends AssessmentScore {
  const AssessmentScoreModel({
    required super.letter,
    required super.score,
  });

  factory AssessmentScoreModel.fromJson(Map<String, dynamic> json) {
    return AssessmentScoreModel(
      letter: json['letter'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0,
    );
  }

  factory AssessmentScoreModel.fromEntity(AssessmentScore entity) {
    return AssessmentScoreModel(letter: entity.letter, score: entity.score);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'letter': letter,
        'score': score,
      };
}
