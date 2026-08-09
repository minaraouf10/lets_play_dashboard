import '../../domain/entities/lesson_stage.dart';

/// Firestore/JSON representation of a [LessonStage].
class LessonStageModel extends LessonStage {
  const LessonStageModel({
    required super.name,
    required super.arabicName,
    required super.completionPercent,
    required super.order,
  });

  factory LessonStageModel.fromJson(Map<String, dynamic> json) {
    return LessonStageModel(
      name: json['name'] as String? ?? '',
      arabicName: json['arabicName'] as String? ?? '',
      completionPercent:
          (json['completionPercent'] as num?)?.toDouble() ?? 0,
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  factory LessonStageModel.fromEntity(LessonStage entity) {
    return LessonStageModel(
      name: entity.name,
      arabicName: entity.arabicName,
      completionPercent: entity.completionPercent,
      order: entity.order,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'arabicName': arabicName,
        'completionPercent': completionPercent,
        'order': order,
      };
}
