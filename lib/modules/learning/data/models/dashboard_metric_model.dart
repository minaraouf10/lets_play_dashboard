import '../../domain/entities/dashboard_metric.dart';

/// Firestore/JSON representation of a [DashboardMetric].
///
/// Models extend their entity so repositories can return them directly, while
/// the serialisation logic stays confined to the data layer.
class DashboardMetricModel extends DashboardMetric {
  const DashboardMetricModel({
    required super.kind,
    required super.value,
    required super.changePercent,
    required super.caption,
  });

  factory DashboardMetricModel.fromJson(Map<String, dynamic> json) {
    return DashboardMetricModel(
      kind: _kindFromKey(json['kind'] as String?),
      value: (json['value'] as num?)?.toInt() ?? 0,
      changePercent: (json['changePercent'] as num?)?.toDouble() ?? 0,
      caption: json['caption'] as String? ?? '',
    );
  }

  factory DashboardMetricModel.fromEntity(DashboardMetric entity) {
    return DashboardMetricModel(
      kind: entity.kind,
      value: entity.value,
      changePercent: entity.changePercent,
      caption: entity.caption,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'kind': _keyFromKind(kind),
        'value': value,
        'changePercent': changePercent,
        'caption': caption,
      };

  /// Unknown keys fall back to `learners` rather than throwing, so one bad
  /// document can't blank the whole dashboard.
  static MetricKind _kindFromKey(String? key) => switch (key) {
        'learners' => MetricKind.learners,
        'lessons_completed' => MetricKind.lessonsCompleted,
        'letters_mastered' => MetricKind.lettersMastered,
        'time_spent' => MetricKind.timeSpent,
        _ => MetricKind.learners,
      };

  static String _keyFromKind(MetricKind kind) => switch (kind) {
        MetricKind.learners => 'learners',
        MetricKind.lessonsCompleted => 'lessons_completed',
        MetricKind.lettersMastered => 'letters_mastered',
        MetricKind.timeSpent => 'time_spent',
      };
}
