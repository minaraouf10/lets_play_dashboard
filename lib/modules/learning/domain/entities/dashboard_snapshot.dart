import 'package:equatable/equatable.dart';

import 'dashboard_metric.dart';
import 'engagement_stats.dart';
import 'lesson_stage.dart';
import 'letter_mastery.dart';

/// The reporting window the dashboard is showing.
enum DateRange {
  last30Days('Last 30 days', 30),
  last90Days('Last 90 days', 90),
  thisQuarter('This quarter', 90);

  const DateRange(this.label, this.days);

  final String label;
  final int days;
}

/// Everything one dashboard render needs, fetched as a single aggregate.
///
/// Keeping this as one entity means the UI has a single source of truth and
/// cannot show mismatched panels from different reporting windows.
class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.range,
    required this.metrics,
    required this.progressSeries,
    required this.pronunciationAccuracy,
    required this.stages,
    required this.assessments,
    required this.engagement,
    required this.alphabet,
    required this.generatedAt,
    required this.isSampleData,
  });

  final DateRange range;

  /// The four headline KPI cards, in display order.
  final List<DashboardMetric> metrics;

  /// Cumulative lessons completed, weekly.
  final List<TimeSeriesPoint> progressSeries;

  /// Average pronunciation accuracy, 0–100.
  final double pronunciationAccuracy;

  /// Completion rate per lesson stage.
  final List<LessonStage> stages;

  /// Average quiz score per letter.
  final List<AssessmentScore> assessments;

  final EngagementStats engagement;

  /// Mastery state for all 28 letters.
  final List<LetterMastery> alphabet;

  final DateTime generatedAt;

  /// True when the figures are the illustrative sample set rather than live
  /// pilot data — the footer says so either way.
  final bool isSampleData;

  int get masteredLetterCount =>
      alphabet.where((LetterMastery l) => l.isMastered).length;

  int get totalLetterCount => alphabet.length;

  /// Mean completion across stages, shown in the section pill.
  double get overallCompletion {
    if (stages.isEmpty) return 0;
    final double sum = stages.fold<double>(
      0,
      (double acc, LessonStage s) => acc + s.completionPercent,
    );
    return sum / stages.length;
  }

  /// Mean mastery across unlocked letters, shown under the alphabet grid.
  double get averageMastery {
    final Iterable<double> scores = alphabet
        .where((LetterMastery l) => l.isMastered && l.masteryPercent != null)
        .map((LetterMastery l) => l.masteryPercent!);
    if (scores.isEmpty) return 0;
    return scores.reduce((double a, double b) => a + b) / scores.length;
  }

  /// Mean assessment score, shown in the assessment section pill.
  double get averageAssessmentScore {
    if (assessments.isEmpty) return 0;
    final double sum = assessments.fold<double>(
      0,
      (double acc, AssessmentScore a) => acc + a.score,
    );
    return sum / assessments.length;
  }

  @override
  List<Object?> get props => <Object?>[
        range,
        metrics,
        progressSeries,
        pronunciationAccuracy,
        stages,
        assessments,
        engagement,
        alphabet,
        generatedAt,
        isSampleData,
      ];
}
