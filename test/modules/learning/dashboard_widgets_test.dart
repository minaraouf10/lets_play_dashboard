import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/theme/app_colors.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_metric.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/engagement_stats.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/lesson_stage.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/letter_mastery.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/accuracy_gauge.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/alphabet_grid.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/kpi_card.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/retention_row.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/stage_completion_list.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 420, child: child)),
      ),
    );

void main() {
  _kpiOverflowRegression();

  testWidgets('AccuracyGauge shows its percentage centred in the ring', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrap(const AccuracyGauge(percent: 87)));
    await tester.pumpAndSettle();

    expect(find.text('87%'), findsOneWidget);

    // The label must sit at the gauge's centre, not drift to a corner.
    final Offset gaugeCentre =
        tester.getCenter(find.byType(AccuracyGauge));
    final Offset labelCentre = tester.getCenter(find.text('87%'));
    expect((gaugeCentre - labelCentre).distance, lessThan(1.0));
  });

  testWidgets('StageCompletionList renders a track per stage', (
    WidgetTester tester,
  ) async {
    const List<LessonStage> stages = <LessonStage>[
      LessonStage(
        name: 'Build the letter',
        arabicName: 'بناء الحرف',
        completionPercent: 92,
        order: 0,
      ),
      LessonStage(
        name: 'Form the word',
        arabicName: 'كوّن الكلمة',
        completionPercent: 69,
        order: 1,
      ),
    ];

    await tester.pumpWidget(
      _wrap(
        const StageCompletionList(
          stages: stages,
          colors: <Color>[AppColors.cobalt, AppColors.gold],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('92%'), findsOneWidget);
    expect(find.text('69%'), findsOneWidget);
  });

  testWidgets('RetentionRow labels each bucket', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const RetentionRow(
          buckets: <RetentionBucket>[
            RetentionBucket(dayOffset: 1, percent: 68),
            RetentionBucket(dayOffset: 7, percent: 41),
            RetentionBucket(dayOffset: 30, percent: 26),
          ],
        ),
      ),
    );

    expect(find.text('68%'), findsOneWidget);
    expect(find.text('DAY 7'), findsOneWidget);
    expect(find.text('26%'), findsOneWidget);
  });

  testWidgets('AlphabetGrid lays 28 letters out in 7 columns', (
    WidgetTester tester,
  ) async {
    const List<String> letters = <String>[
      'ا', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر',
      'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف',
      'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي',
    ];

    await tester.pumpWidget(
      _wrap(
        AlphabetGrid(
          letters: <LetterMastery>[
            for (final String letter in letters)
              LetterMastery(
                letter: letter,
                isMastered: letters.indexOf(letter) < 5,
                masteryPercent: letters.indexOf(letter) < 5 ? 82 : null,
              ),
          ],
          masteredColors: const <Color>[
            AppColors.coral,
            AppColors.cobalt,
            AppColors.tangerine,
            AppColors.green,
            AppColors.gold,
          ],
        ),
      ),
    );

    // Every letter is present exactly once.
    for (final String letter in letters) {
      expect(find.text(letter), findsOneWidget, reason: 'missing $letter');
    }

    // RTL ordering: ا (first) sits to the right of ب (second).
    expect(
      tester.getCenter(find.text('ا')).dx,
      greaterThan(tester.getCenter(find.text('ب')).dx),
    );

    // 7 columns: indices 0-6 (ا…خ) share row 0, and index 7 (د) starts row 1.
    expect(
      tester.getCenter(find.text('خ')).dy,
      tester.getCenter(find.text('ا')).dy,
    );
    expect(
      tester.getCenter(find.text('د')).dy,
      greaterThan(tester.getCenter(find.text('ا')).dy),
    );
  });
}

/// Regression: at narrow widths the KPI column overflowed by 1px once
/// ResponsiveGrid's IntrinsicHeight equalised a row.
void _kpiOverflowRegression() {
  testWidgets('KpiCard does not overflow at constrained heights', (
    WidgetTester tester,
  ) async {
    final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);

    // The longest label, at the width a 4-across KPI row produces.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 245,
              child: IntrinsicHeight(
                child: KpiCard(
                  metric: DashboardMetric(
                    kind: MetricKind.lettersMastered,
                    value: 41900,
                    changePercent: 9,
                    caption: '3.4 letters / learner',
                  ),
                  accent: AppColors.tangerine,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      errors.where(
        (FlutterErrorDetails e) =>
            e.exceptionAsString().contains('overflowed'),
      ),
      isEmpty,
      reason: 'KpiCard overflowed: ${errors.map((FlutterErrorDetails e) => e.exceptionAsString())}',
    );
  });
}
