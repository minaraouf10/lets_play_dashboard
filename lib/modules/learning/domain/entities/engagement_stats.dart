import 'package:equatable/equatable.dart';

/// A single point on a time-series chart.
class TimeSeriesPoint extends Equatable {
  const TimeSeriesPoint({
    required this.label,
    required this.value,
  });

  /// X-axis label, e.g. `W1`. Empty when the axis skips this tick.
  final String label;

  /// The plotted value, in thousands for the dashboard's two area charts.
  final double value;

  @override
  List<Object?> get props => <Object?>[label, value];
}

/// Retention at a given day offset since a learner's first session.
class RetentionBucket extends Equatable {
  const RetentionBucket({
    required this.dayOffset,
    required this.percent,
  });

  /// 1, 7 or 30 — the "DAY N" label in the mock.
  final int dayOffset;

  /// Share of learners still active at that offset, 0–100.
  final double percent;

  String get label => 'DAY $dayOffset';

  @override
  List<Object?> get props => <Object?>[dayOffset, percent];
}

/// Engagement panel: the weekly-active series plus the retention buckets.
class EngagementStats extends Equatable {
  const EngagementStats({
    required this.weeklyActive,
    required this.retention,
    required this.dauMauRatio,
  });

  final List<TimeSeriesPoint> weeklyActive;
  final List<RetentionBucket> retention;

  /// Stickiness ratio, 0–1 (`DAU/MAU 0.42` in the mock).
  final double dauMauRatio;

  @override
  List<Object?> get props => <Object?>[weeklyActive, retention, dauMauRatio];
}
