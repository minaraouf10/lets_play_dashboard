import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/dashboard_metric.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../models/dashboard_metric_model.dart';
import '../models/dashboard_snapshot_model.dart';
import '../models/engagement_stats_model.dart';
import '../models/lesson_stage_model.dart';
import '../models/letter_mastery_model.dart';
import 'dashboard_remote_data_source.dart';

/// In-memory stand-in for [DashboardRemoteDataSource], used before Firestore
/// holds any `dashboard_snapshots` documents.
///
/// Serves the illustrative dataset from the original design mock, so the
/// dashboard renders exactly as designed with no backend at all.
class FakeDashboardDataSource implements DashboardRemoteDataSource {
  const FakeDashboardDataSource();

  /// Stands in for a network round trip so loading states are exercised.
  static const Duration _latency = Duration(milliseconds: 600);

  @override
  Future<DashboardSnapshotModel> fetchSnapshot(DateRange range) async {
    await Future<void>.delayed(_latency);
    return _sampleSnapshot(range);
  }

  @override
  Stream<DashboardSnapshotModel> watchSnapshot(DateRange range) async* {
    await Future<void>.delayed(_latency);
    yield _sampleSnapshot(range);
  }
}

/// Letters unlocked in Level 1, with their average mastery scores.
const Map<String, double> _mastered = <String, double>{
  'ا': 88,
  'ب': 85,
  'ت': 80,
  'ث': 76,
  'ج': 79,
};

/// The sample dataset, scaled to the requested reporting window.
///
/// Shorter windows report proportionally smaller totals so switching the range
/// chip visibly changes the numbers instead of looking broken.
DashboardSnapshotModel _sampleSnapshot(DateRange range) {
  final double scale = switch (range) {
    DateRange.last90Days => 1,
    DateRange.thisQuarter => 0.82,
    DateRange.last30Days => 0.38,
  };

  int scaled(int value) => (value * scale).round();

  return DashboardSnapshotModel(
    range: range,
    metrics: <DashboardMetricModel>[
      DashboardMetricModel(
        kind: MetricKind.learners,
        value: scaled(12480),
        changePercent: 12,
        caption: 'vs previous period',
      ),
      DashboardMetricModel(
        kind: MetricKind.lessonsCompleted,
        value: scaled(86300),
        changePercent: 18,
        caption: '2.4k / day avg',
      ),
      DashboardMetricModel(
        kind: MetricKind.lettersMastered,
        value: scaled(41900),
        changePercent: 9,
        caption: '3.4 letters / learner',
      ),
      DashboardMetricModel(
        kind: MetricKind.timeSpent,
        value: scaled(18200),
        changePercent: 6,
        caption: '21 min / session',
      ),
    ],
    progressSeries: const <TimeSeriesPointModel>[
      TimeSeriesPointModel(label: 'W1', value: 4.2),
      TimeSeriesPointModel(label: '', value: 7.1),
      TimeSeriesPointModel(label: 'W3', value: 9.8),
      TimeSeriesPointModel(label: '', value: 13.5),
      TimeSeriesPointModel(label: 'W5', value: 18.9),
      TimeSeriesPointModel(label: '', value: 24.2),
      TimeSeriesPointModel(label: 'W7', value: 31.6),
      TimeSeriesPointModel(label: '', value: 39.1),
      TimeSeriesPointModel(label: 'W9', value: 48.7),
      TimeSeriesPointModel(label: '', value: 58.4),
      TimeSeriesPointModel(label: 'W11', value: 71.2),
      TimeSeriesPointModel(label: '', value: 86.3),
    ],
    pronunciationAccuracy: 87,
    stages: const <LessonStageModel>[
      LessonStageModel(
        name: 'Build the letter',
        arabicName: 'بناء الحرف',
        completionPercent: 92,
        order: 0,
      ),
      LessonStageModel(
        name: 'Letter forms',
        arabicName: 'أشكال الحرف',
        completionPercent: 81,
        order: 1,
      ),
      LessonStageModel(
        name: 'Missing block',
        arabicName: 'المكعّب الناقص',
        completionPercent: 77,
        order: 2,
      ),
      LessonStageModel(
        name: 'Listen & choose',
        arabicName: 'اسمع واختَر',
        completionPercent: 84,
        order: 3,
      ),
      LessonStageModel(
        name: 'Form the word',
        arabicName: 'كوّن الكلمة',
        completionPercent: 69,
        order: 4,
      ),
      LessonStageModel(
        name: 'Listen & repeat',
        arabicName: 'اسمع وكرّر',
        completionPercent: 58,
        order: 5,
      ),
    ],
    assessments: const <AssessmentScoreModel>[
      AssessmentScoreModel(letter: 'ا', score: 88),
      AssessmentScoreModel(letter: 'ب', score: 85),
      AssessmentScoreModel(letter: 'ت', score: 80),
      AssessmentScoreModel(letter: 'ث', score: 76),
      AssessmentScoreModel(letter: 'ج', score: 79),
    ],
    engagement: const EngagementStatsModel(
      weeklyActive: <TimeSeriesPointModel>[
        TimeSeriesPointModel(label: '', value: 3.1),
        TimeSeriesPointModel(label: '', value: 3.4),
        TimeSeriesPointModel(label: '', value: 3.9),
        TimeSeriesPointModel(label: '', value: 4.1),
        TimeSeriesPointModel(label: '', value: 4.6),
        TimeSeriesPointModel(label: '', value: 5.0),
        TimeSeriesPointModel(label: '', value: 5.4),
        TimeSeriesPointModel(label: '', value: 5.9),
        TimeSeriesPointModel(label: '', value: 6.3),
        TimeSeriesPointModel(label: '', value: 6.8),
        TimeSeriesPointModel(label: '', value: 7.2),
        TimeSeriesPointModel(label: '', value: 7.9),
      ],
      retention: <RetentionBucketModel>[
        RetentionBucketModel(dayOffset: 1, percent: 68),
        RetentionBucketModel(dayOffset: 7, percent: 41),
        RetentionBucketModel(dayOffset: 30, percent: 26),
      ],
      dauMauRatio: 0.42,
    ),
    alphabet: <LetterMasteryModel>[
      for (final String letter in AppConstants.arabicAlphabet)
        LetterMasteryModel(
          letter: letter,
          isMastered: _mastered.containsKey(letter),
          masteryPercent: _mastered[letter],
        ),
    ],
    generatedAt: DateTime.now(),
    isSampleData: true,
  );
}
