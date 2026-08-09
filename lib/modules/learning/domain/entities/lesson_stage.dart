import 'package:equatable/equatable.dart';

/// One of the six stages a learner works through for each Arabic letter.
class LessonStage extends Equatable {
  const LessonStage({
    required this.name,
    required this.arabicName,
    required this.completionPercent,
    required this.order,
  });

  /// English stage name, e.g. `Build the letter`.
  final String name;

  /// Arabic stage name, e.g. `بناء الحرف`.
  final String arabicName;

  /// Share of learners who finished this stage, 0–100.
  final double completionPercent;

  /// Position in the lesson flow, starting at 0.
  final int order;

  /// Fraction form used to drive progress bars.
  double get completionFraction => (completionPercent / 100).clamp(0.0, 1.0);

  @override
  List<Object?> get props =>
      <Object?>[name, arabicName, completionPercent, order];
}
