import 'package:lets_play_dashboard/core/constants/app_constants.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_metric.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/engagement_stats.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/lesson_stage.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/letter_mastery.dart';

/// The illustrative dataset from the original dashboard mock, as entities.
///
/// Values match the source page exactly so tests assert against the same
/// figures the design was reviewed with.
DashboardSnapshot buildSampleSnapshot({
  DateRange range = DateRange.last90Days,
}) {
  const List<String> masteredLetters = <String>['ا', 'ب', 'ت', 'ث', 'ج'];
  const Map<String, double> masteryScores = <String, double>{
    'ا': 88,
    'ب': 85,
    'ت': 80,
    'ث': 76,
    'ج': 79,
  };

  return DashboardSnapshot(
    range: range,
    metrics: const <DashboardMetric>[
      DashboardMetric(
        kind: MetricKind.learners,
        value: 12480,
        changePercent: 12,
        caption: 'vs previous period',
      ),
      DashboardMetric(
        kind: MetricKind.lessonsCompleted,
        value: 86300,
        changePercent: 18,
        caption: '2.4k / day avg',
      ),
      DashboardMetric(
        kind: MetricKind.lettersMastered,
        value: 41900,
        changePercent: 9,
        caption: '3.4 letters / learner',
      ),
      DashboardMetric(
        kind: MetricKind.timeSpent,
        value: 18200,
        changePercent: 6,
        caption: '21 min / session',
      ),
    ],
    progressSeries: const <TimeSeriesPoint>[
      TimeSeriesPoint(label: 'W1', value: 4.2),
      TimeSeriesPoint(label: '', value: 7.1),
      TimeSeriesPoint(label: 'W3', value: 9.8),
      TimeSeriesPoint(label: '', value: 13.5),
      TimeSeriesPoint(label: 'W5', value: 18.9),
      TimeSeriesPoint(label: '', value: 24.2),
      TimeSeriesPoint(label: 'W7', value: 31.6),
      TimeSeriesPoint(label: '', value: 39.1),
      TimeSeriesPoint(label: 'W9', value: 48.7),
      TimeSeriesPoint(label: '', value: 58.4),
      TimeSeriesPoint(label: 'W11', value: 71.2),
      TimeSeriesPoint(label: '', value: 86.3),
    ],
    pronunciationAccuracy: 87,
    stages: const <LessonStage>[
      LessonStage(
        name: 'Build the letter',
        arabicName: 'بناء الحرف',
        completionPercent: 92,
        order: 0,
      ),
      LessonStage(
        name: 'Letter forms',
        arabicName: 'أشكال الحرف',
        completionPercent: 81,
        order: 1,
      ),
      LessonStage(
        name: 'Missing block',
        arabicName: 'المكعّب الناقص',
        completionPercent: 77,
        order: 2,
      ),
      LessonStage(
        name: 'Listen & choose',
        arabicName: 'اسمع واختَر',
        completionPercent: 84,
        order: 3,
      ),
      LessonStage(
        name: 'Form the word',
        arabicName: 'كوّن الكلمة',
        completionPercent: 69,
        order: 4,
      ),
      LessonStage(
        name: 'Listen & repeat',
        arabicName: 'اسمع وكرّر',
        completionPercent: 58,
        order: 5,
      ),
    ],
    assessments: const <AssessmentScore>[
      AssessmentScore(letter: 'ا', score: 88),
      AssessmentScore(letter: 'ب', score: 85),
      AssessmentScore(letter: 'ت', score: 80),
      AssessmentScore(letter: 'ث', score: 76),
      AssessmentScore(letter: 'ج', score: 79),
    ],
    engagement: const EngagementStats(
      weeklyActive: <TimeSeriesPoint>[
        TimeSeriesPoint(label: '', value: 3.1),
        TimeSeriesPoint(label: '', value: 3.4),
        TimeSeriesPoint(label: '', value: 3.9),
        TimeSeriesPoint(label: '', value: 4.1),
        TimeSeriesPoint(label: '', value: 4.6),
        TimeSeriesPoint(label: '', value: 5.0),
        TimeSeriesPoint(label: '', value: 5.4),
        TimeSeriesPoint(label: '', value: 5.9),
        TimeSeriesPoint(label: '', value: 6.3),
        TimeSeriesPoint(label: '', value: 6.8),
        TimeSeriesPoint(label: '', value: 7.2),
        TimeSeriesPoint(label: '', value: 7.9),
      ],
      retention: <RetentionBucket>[
        RetentionBucket(dayOffset: 1, percent: 68),
        RetentionBucket(dayOffset: 7, percent: 41),
        RetentionBucket(dayOffset: 30, percent: 26),
      ],
      dauMauRatio: 0.42,
    ),
    alphabet: <LetterMastery>[
      for (final String letter in AppConstants.arabicAlphabet)
        LetterMastery(
          letter: letter,
          isMastered: masteredLetters.contains(letter),
          masteryPercent: masteryScores[letter],
        ),
    ],
    generatedAt: DateTime(2026, 8, 9),
    isSampleData: true,
  );
}
