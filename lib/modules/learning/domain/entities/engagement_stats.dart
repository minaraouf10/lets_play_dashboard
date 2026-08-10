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

  /// Days since a learner's first session — typically 1, 7 or 30.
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

  /// Stickiness ratio, 0–1: daily actives divided by monthly actives.
  final double dauMauRatio;

  @override
  List<Object?> get props => <Object?>[weeklyActive, retention, dauMauRatio];
}
