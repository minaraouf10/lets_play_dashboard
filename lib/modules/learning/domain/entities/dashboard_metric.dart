import 'package:equatable/equatable.dart';

/// Which headline KPI a [DashboardMetric] represents.
///
/// Modelled as an enum rather than a free string so the presentation layer can
/// switch on it exhaustively and the compiler catches a missed case.
enum MetricKind {
  learners,
  lessonsCompleted,
  lettersMastered,
  timeSpent;

  /// English label shown in the card eyebrow.
  String get label => switch (this) {
        MetricKind.learners => 'Learners',
        MetricKind.lessonsCompleted => 'Lessons completed',
        MetricKind.lettersMastered => 'Arabic letters mastered',
        MetricKind.timeSpent => 'Time spent learning',
      };

  /// Arabic label shown beneath the English one.
  String get arabicLabel => switch (this) {
        MetricKind.learners => 'عدد المستخدمين',
        MetricKind.lessonsCompleted => 'الدروس المكتملة',
        MetricKind.lettersMastered => 'الحروف المُتقَنة',
        MetricKind.timeSpent => 'وقت التعلّم',
      };

  /// Unit suffix rendered after the value, if any.
  String? get unit => switch (this) {
        MetricKind.timeSpent => 'hrs',
        _ => null,
      };
}

/// One headline KPI card: a value, its period-over-period change, and the
/// supporting caption printed beneath it.
class DashboardMetric extends Equatable {
  const DashboardMetric({
    required this.kind,
    required this.value,
    required this.changePercent,
    required this.caption,
  });

  final MetricKind kind;

  /// The raw figure — learners, lessons, letters, or hours.
  final int value;

  /// Percentage change against the previous period. Positive means growth.
  final double changePercent;

  /// Supporting detail, e.g. `2.4k / day avg`.
  final String caption;

  bool get isPositive => changePercent >= 0;

  @override
  List<Object?> get props => <Object?>[kind, value, changePercent, caption];
}
