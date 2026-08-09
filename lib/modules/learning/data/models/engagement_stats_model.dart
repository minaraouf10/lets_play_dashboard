import '../../domain/entities/engagement_stats.dart';

/// Firestore/JSON representation of a [TimeSeriesPoint].
class TimeSeriesPointModel extends TimeSeriesPoint {
  const TimeSeriesPointModel({
    required super.label,
    required super.value,
  });

  factory TimeSeriesPointModel.fromJson(Map<String, dynamic> json) {
    return TimeSeriesPointModel(
      label: json['label'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0,
    );
  }

  factory TimeSeriesPointModel.fromEntity(TimeSeriesPoint entity) {
    return TimeSeriesPointModel(label: entity.label, value: entity.value);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'value': value,
      };
}

/// Firestore/JSON representation of a [RetentionBucket].
class RetentionBucketModel extends RetentionBucket {
  const RetentionBucketModel({
    required super.dayOffset,
    required super.percent,
  });

  factory RetentionBucketModel.fromJson(Map<String, dynamic> json) {
    return RetentionBucketModel(
      dayOffset: (json['dayOffset'] as num?)?.toInt() ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
    );
  }

  factory RetentionBucketModel.fromEntity(RetentionBucket entity) {
    return RetentionBucketModel(
      dayOffset: entity.dayOffset,
      percent: entity.percent,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'dayOffset': dayOffset,
        'percent': percent,
      };
}

/// Firestore/JSON representation of [EngagementStats].
class EngagementStatsModel extends EngagementStats {
  const EngagementStatsModel({
    required super.weeklyActive,
    required super.retention,
    required super.dauMauRatio,
  });

  factory EngagementStatsModel.fromJson(Map<String, dynamic> json) {
    return EngagementStatsModel(
      weeklyActive: (json['weeklyActive'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(TimeSeriesPointModel.fromJson)
          .toList(growable: false),
      retention: (json['retention'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(RetentionBucketModel.fromJson)
          .toList(growable: false),
      dauMauRatio: (json['dauMauRatio'] as num?)?.toDouble() ?? 0,
    );
  }

  factory EngagementStatsModel.fromEntity(EngagementStats entity) {
    return EngagementStatsModel(
      weeklyActive: entity.weeklyActive,
      retention: entity.retention,
      dauMauRatio: entity.dauMauRatio,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'weeklyActive': weeklyActive
            .map(
              (TimeSeriesPoint p) => TimeSeriesPointModel.fromEntity(p).toJson(),
            )
            .toList(growable: false),
        'retention': retention
            .map(
              (RetentionBucket r) =>
                  RetentionBucketModel.fromEntity(r).toJson(),
            )
            .toList(growable: false),
        'dauMauRatio': dauMauRatio,
      };
}
