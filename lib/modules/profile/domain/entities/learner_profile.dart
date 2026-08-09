import 'package:equatable/equatable.dart';

/// A learner's profile and cumulative progress.
class LearnerProfile extends Equatable {
  const LearnerProfile({
    required this.id,
    required this.displayName,
    required this.lettersMastered,
    required this.lessonsCompleted,
    required this.minutesLearned,
    this.avatarUrl,
    this.level = 1,
  });

  final String id;
  final String displayName;

  /// Count of letters the learner has mastered.
  final int lettersMastered;

  final int lessonsCompleted;

  /// Total learning time, in minutes.
  final int minutesLearned;

  /// Firebase Storage download URL for the avatar.
  final String? avatarUrl;

  final int level;

  LearnerProfile copyWith({String? displayName, String? avatarUrl}) {
    return LearnerProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      lettersMastered: lettersMastered,
      lessonsCompleted: lessonsCompleted,
      minutesLearned: minutesLearned,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      level: level,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        displayName,
        lettersMastered,
        lessonsCompleted,
        minutesLearned,
        avatarUrl,
        level,
      ];
}
