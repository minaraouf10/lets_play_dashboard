import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/dashboard_metric.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/engagement_stats.dart';
import '../../domain/entities/lesson_stage.dart';
import '../../domain/entities/letter_mastery.dart';
import 'dashboard_metric_model.dart';
import 'engagement_stats_model.dart';
import 'lesson_stage_model.dart';
import 'letter_mastery_model.dart';

/// Firestore/JSON representation of a whole [DashboardSnapshot].
class DashboardSnapshotModel extends DashboardSnapshot {
  const DashboardSnapshotModel({
    required super.range,
    required super.metrics,
    required super.progressSeries,
    required super.pronunciationAccuracy,
    required super.stages,
    required super.assessments,
    required super.engagement,
    required super.alphabet,
    required super.generatedAt,
    required super.isSampleData,
  });

  factory DashboardSnapshotModel.fromJson(Map<String, dynamic> json) {
    return DashboardSnapshotModel(
      range: _rangeFromKey(json['range'] as String?),
      metrics: (json['metrics'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(DashboardMetricModel.fromJson)
          .toList(growable: false),
      progressSeries:
          (json['progressSeries'] as List<dynamic>? ?? <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .map(TimeSeriesPointModel.fromJson)
              .toList(growable: false),
      pronunciationAccuracy:
          (json['pronunciationAccuracy'] as num?)?.toDouble() ?? 0,
      stages: (json['stages'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(LessonStageModel.fromJson)
          .toList(growable: false),
      assessments: (json['assessments'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(AssessmentScoreModel.fromJson)
          .toList(growable: false),
      engagement: EngagementStatsModel.fromJson(
        json['engagement'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      alphabet: (json['alphabet'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(LetterMasteryModel.fromJson)
          .toList(growable: false),
      generatedAt: _parseDate(json['generatedAt']),
      isSampleData: json['isSampleData'] as bool? ?? false,
    );
  }

  factory DashboardSnapshotModel.fromEntity(DashboardSnapshot entity) {
    return DashboardSnapshotModel(
      range: entity.range,
      metrics: entity.metrics,
      progressSeries: entity.progressSeries,
      pronunciationAccuracy: entity.pronunciationAccuracy,
      stages: entity.stages,
      assessments: entity.assessments,
      engagement: entity.engagement,
      alphabet: entity.alphabet,
      generatedAt: entity.generatedAt,
      isSampleData: entity.isSampleData,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'range': _keyFromRange(range),
        'metrics': metrics
            .map((DashboardMetric m) =>
                DashboardMetricModel.fromEntity(m).toJson())
            .toList(growable: false),
        'progressSeries': progressSeries
            .map((TimeSeriesPoint p) =>
                TimeSeriesPointModel.fromEntity(p).toJson())
            .toList(growable: false),
        'pronunciationAccuracy': pronunciationAccuracy,
        'stages': stages
            .map((LessonStage s) => LessonStageModel.fromEntity(s).toJson())
            .toList(growable: false),
        'assessments': assessments
            .map((AssessmentScore a) =>
                AssessmentScoreModel.fromEntity(a).toJson())
            .toList(growable: false),
        'engagement':
            EngagementStatsModel.fromEntity(engagement).toJson(),
        'alphabet': alphabet
            .map((LetterMastery l) =>
                LetterMasteryModel.fromEntity(l).toJson())
            .toList(growable: false),
        'generatedAt': generatedAt.toIso8601String(),
        'isSampleData': isSampleData,
      };

  /// Firestore returns a [Timestamp]; the REST API returns an ISO string.
  /// Both are accepted so one model serves both data sources.
  static DateTime _parseDate(Object? raw) => switch (raw) {
        final Timestamp timestamp => timestamp.toDate(),
        final String iso => DateTime.tryParse(iso) ?? DateTime.now(),
        final int millis => DateTime.fromMillisecondsSinceEpoch(millis),
        _ => DateTime.now(),
      };

  static DateRange _rangeFromKey(String? key) => switch (key) {
        'last_30_days' => DateRange.last30Days,
        'this_quarter' => DateRange.thisQuarter,
        _ => DateRange.last90Days,
      };

  static String _keyFromRange(DateRange range) => switch (range) {
        DateRange.last30Days => 'last_30_days',
        DateRange.last90Days => 'last_90_days',
        DateRange.thisQuarter => 'this_quarter',
      };
}
