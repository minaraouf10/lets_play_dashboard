import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/brick_card.dart';
import '../../../../core/widgets/responsive_grid.dart';
import '../../../../core/widgets/rise_in.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/letter_mastery.dart';
import '../cubit/dashboard_cubit.dart';
import 'accuracy_gauge.dart';
import 'alphabet_grid.dart';
import 'area_chart.dart';
import 'assessment_bar_chart.dart';
import 'dashboard_header.dart';
import 'kpi_card.dart';
import 'retention_row.dart';
import 'stage_completion_list.dart';

/// The full dashboard layout: header, four KPI cards, and the five panels,
/// laid out on the same 12-column grid as the source page.
class DashboardBody extends StatelessWidget {
  const DashboardBody({required this.state, super.key});

  final DashboardState state;

  /// KPI accents in source order: cobalt, coral, tangerine, gold.
  static const List<Color> _kpiAccents = <Color>[
    AppColors.cobalt,
    AppColors.coral,
    AppColors.tangerine,
    AppColors.gold,
  ];

  /// Stage track colours, matching the `STAGES` array in the script.
  static const List<Color> _stageColors = <Color>[
    AppColors.cobalt,
    AppColors.tangerine,
    AppColors.coral,
    AppColors.green,
    AppColors.gold,
    AppColors.cobalt,
  ];

  /// Assessment bar colours, matching the `bars()` call in the script.
  static const List<Color> _assessmentColors = <Color>[
    AppColors.coral,
    AppColors.cobalt,
    AppColors.tangerine,
    AppColors.green,
    AppColors.gold,
  ];

  /// Mastered-tile colours, matching the `MASTERED` map in the script.
  static const List<Color> _masteredColors = <Color>[
    AppColors.coral,
    AppColors.cobalt,
    AppColors.tangerine,
    AppColors.green,
    AppColors.gold,
  ];

  @override
  Widget build(BuildContext context) {
    final DashboardSnapshot? snapshot = state.snapshot;
    if (snapshot == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DashboardHeader(
          range: state.range,
          isSampleData: snapshot.isSampleData,
          onRangeChanged: (DateRange range) =>
              context.read<DashboardCubit>().changeRange(range),
        ),

        // Row 1 — four KPI cards at `.col-3` each.
        ResponsiveGrid(
          cells: <GridCell>[
            for (int i = 0; i < snapshot.metrics.length; i++)
              GridCell(
                desktopSpan: 3,
                child: RiseIn(
                  index: i,
                  child: KpiCard(
                    metric: snapshot.metrics[i],
                    accent: _kpiAccents[i % _kpiAccents.length],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppDimens.gridGap),

        // Row 2 — learning progress (col-8) and pronunciation gauge (col-4).
        ResponsiveGrid(
          cells: <GridCell>[
            GridCell(
              desktopSpan: 8,
              child: RiseIn(
                index: 4,
                child: _ProgressCard(snapshot: snapshot),
              ),
            ),
            GridCell(
              desktopSpan: 4,
              child: RiseIn(
                index: 5,
                child: _PronunciationCard(snapshot: snapshot),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.gridGap),

        // Row 3 — completion rates and assessment scores, `.col-6` each.
        ResponsiveGrid(
          cells: <GridCell>[
            GridCell(
              desktopSpan: 6,
              child: RiseIn(
                index: 6,
                child: _CompletionCard(
                  snapshot: snapshot,
                  colors: _stageColors,
                ),
              ),
            ),
            GridCell(
              desktopSpan: 6,
              child: RiseIn(
                index: 6,
                child: _AssessmentCard(
                  snapshot: snapshot,
                  colors: _assessmentColors,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.gridGap),

        // Row 4 — engagement and the alphabet grid, `.col-6` each.
        ResponsiveGrid(
          cells: <GridCell>[
            GridCell(
              desktopSpan: 6,
              child: RiseIn(
                index: 6,
                child: _EngagementCard(snapshot: snapshot),
              ),
            ),
            GridCell(
              desktopSpan: 6,
              child: RiseIn(
                index: 6,
                child: _AlphabetCard(
                  snapshot: snapshot,
                  colors: _masteredColors,
                ),
              ),
            ),
          ],
        ),

        const DashboardFooter(),
      ],
    );
  }
}

/// "Learning progress" — cumulative lessons, weekly.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return BrickCard(
      studColor: AppColors.cobalt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SectionHeader(
            title: 'Learning progress',
            caption:
                'Cumulative lessons completed across the pilot · weekly',
            pill: StatusPill(label: 'On track', color: AppColors.cobalt),
          ),
          AreaChart(
            points: snapshot.progressSeries,
            color: AppColors.cobalt,
            maxY: 95,
          ),
        ],
      ),
    );
  }
}

/// "Pronunciation accuracy" — the radial gauge and its legend.
class _PronunciationCard extends StatelessWidget {
  const _PronunciationCard({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return BrickCard(
      studColor: AppColors.green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SectionHeader(
            title: 'Pronunciation accuracy',
            caption: 'دقة النطق — تقييم Azure',
            captionIsArabic: true,
          ),
          const SizedBox(height: 4),
          Center(
            child: AccuracyGauge(percent: snapshot.pronunciationAccuracy),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'avg across “Listen & repeat”',
              style: AppTypography.gaugeCaption,
            ),
          ),
          const ChartLegend(
            entries: <({Color color, String label})>[
              (color: AppColors.green, label: 'Passed ≥ 60%'),
              (color: AppColors.track, label: 'Needs practice'),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Completion rates" — one track per lesson stage.
class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.snapshot, required this.colors});

  final DashboardSnapshot snapshot;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return BrickCard(
      studColor: AppColors.coral,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SectionHeader(
            title: 'Completion rates',
            caption: 'Share of learners finishing each of the '
                '${AppConstants.lessonStageCount} lesson stages',
            pill: StatusPill(
              label: '${Formatters.percent(snapshot.overallCompletion)} '
                  'overall',
              color: AppColors.coral,
            ),
          ),
          StageCompletionList(stages: snapshot.stages, colors: colors),
        ],
      ),
    );
  }
}

/// "Assessment scores" — average end-of-letter quiz score.
class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({required this.snapshot, required this.colors});

  final DashboardSnapshot snapshot;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return BrickCard(
      studColor: AppColors.tangerine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SectionHeader(
            title: 'Assessment scores',
            caption: 'Average end-of-letter quiz score · Level 1',
            pill: StatusPill(
              label: '${snapshot.averageAssessmentScore.round()} / 100 avg',
              color: AppColors.tangerine,
            ),
          ),
          AssessmentBarChart(
            scores: snapshot.assessments,
            colors: colors,
          ),
        ],
      ),
    );
  }
}

/// "Engagement & retention" — weekly actives plus the three retention tiles.
class _EngagementCard extends StatelessWidget {
  const _EngagementCard({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return BrickCard(
      studColor: AppColors.cobalt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SectionHeader(
            title: 'Engagement & retention',
            caption: 'Weekly active learners, and how many return over time',
            pill: StatusPill(
              label: 'DAU/MAU '
                  '${Formatters.ratio(snapshot.engagement.dauMauRatio)}',
              color: AppColors.green,
            ),
          ),
          AreaChart(
            points: snapshot.engagement.weeklyActive,
            color: AppColors.green,
            maxY: 9,
            height: 170,
            bottomPadding: 22,
          ),
          RetentionRow(buckets: snapshot.engagement.retention),
        ],
      ),
    );
  }
}

/// "Arabic letters mastered" — the 28-tile alphabet grid.
class _AlphabetCard extends StatelessWidget {
  const _AlphabetCard({required this.snapshot, required this.colors});

  final DashboardSnapshot snapshot;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final String masteredLetters = snapshot.alphabet
        .where((LetterMastery l) => l.isMastered)
        .map((LetterMastery l) => l.letter)
        .join(' · ');

    return BrickCard(
      studColor: AppColors.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SectionHeader(
            title: 'Arabic letters mastered',
            caption: 'Level 1 unlocked · full alphabet rolls out next',
            pill: StatusPill(
              label: '${snapshot.masteredLetterCount} / '
                  '${snapshot.totalLetterCount}',
              color: AppColors.gold,
              foregroundColor: AppColors.onGold,
            ),
          ),
          AlphabetGrid(
            letters: snapshot.alphabet,
            masteredColors: colors,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 11),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Text(
                    '$masteredLetters مُتقَنة في المستوى الأول',
                    style: AppTypography.alphabetFooter,
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'avg mastery '
                  '${Formatters.percent(snapshot.averageMastery)}',
                  style: AppTypography.alphabetFooter,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
