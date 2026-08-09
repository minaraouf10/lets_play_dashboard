import '../../domain/entities/learner_profile.dart';

/// Firestore/JSON representation of a [LearnerProfile].
class LearnerProfileModel extends LearnerProfile {
  const LearnerProfileModel({
    required super.id,
    required super.displayName,
    required super.lettersMastered,
    required super.lessonsCompleted,
    required super.minutesLearned,
    super.avatarUrl,
    super.level,
  });

  factory LearnerProfileModel.fromJson(Map<String, dynamic> json) {
    return LearnerProfileModel(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      lettersMastered: (json['lettersMastered'] as num?)?.toInt() ?? 0,
      lessonsCompleted: (json['lessonsCompleted'] as num?)?.toInt() ?? 0,
      minutesLearned: (json['minutesLearned'] as num?)?.toInt() ?? 0,
      avatarUrl: json['avatarUrl'] as String?,
      level: (json['level'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'displayName': displayName,
        'lettersMastered': lettersMastered,
        'lessonsCompleted': lessonsCompleted,
        'minutesLearned': minutesLearned,
        'avatarUrl': avatarUrl,
        'level': level,
      };
}
