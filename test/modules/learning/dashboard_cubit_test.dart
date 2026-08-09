import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/errors/failures.dart';
import 'package:lets_play_dashboard/core/utils/usecase.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_metric.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/engagement_stats.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/lesson_stage.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/letter_mastery.dart';
import 'package:lets_play_dashboard/modules/learning/domain/usecases/get_dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/cubit/dashboard_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetDashboardSnapshot extends Mock implements GetDashboardSnapshot {}

class _MockWatchDashboardSnapshot extends Mock
    implements WatchDashboardSnapshot {}

class _MockRefreshDashboard extends Mock implements RefreshDashboard {}

DashboardSnapshot _snapshot({DateRange range = DateRange.last90Days}) {
  return DashboardSnapshot(
    range: range,
    metrics: const <DashboardMetric>[],
    progressSeries: const <TimeSeriesPoint>[],
    pronunciationAccuracy: 87,
    stages: const <LessonStage>[],
    assessments: const <AssessmentScore>[],
    engagement: const EngagementStats(
      weeklyActive: <TimeSeriesPoint>[],
      retention: <RetentionBucket>[],
      dauMauRatio: 0.42,
    ),
    alphabet: const <LetterMastery>[],
    generatedAt: DateTime(2026, 8, 9),
    isSampleData: true,
  );
}

void main() {
  late _MockGetDashboardSnapshot getSnapshot;
  late _MockWatchDashboardSnapshot watchSnapshot;
  late _MockRefreshDashboard refreshDashboard;

  setUpAll(() {
    registerFallbackValue(const DashboardParams());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getSnapshot = _MockGetDashboardSnapshot();
    watchSnapshot = _MockWatchDashboardSnapshot();
    refreshDashboard = _MockRefreshDashboard();
  });

  DashboardCubit build() => DashboardCubit(
        getSnapshot: getSnapshot,
        watchSnapshot: watchSnapshot,
        refreshDashboard: refreshDashboard,
      );

  group('DashboardCubit.load', () {
    blocTest<DashboardCubit, DashboardState>(
      'emits loading then success when the use case succeeds',
      setUp: () {
        when(() => getSnapshot(any())).thenAnswer(
          (_) async => Right<Failure, DashboardSnapshot>(_snapshot()),
        );
      },
      build: build,
      act: (DashboardCubit cubit) => cubit.load(),
      expect: () => <Matcher>[
        isA<DashboardState>().having(
          (DashboardState s) => s.status,
          'status',
          DashboardStatus.loading,
        ),
        isA<DashboardState>()
            .having(
              (DashboardState s) => s.status,
              'status',
              DashboardStatus.success,
            )
            .having((DashboardState s) => s.hasData, 'hasData', true),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'emits failure and keeps no data when the use case fails',
      setUp: () {
        when(() => getSnapshot(any())).thenAnswer(
          (_) async => const Left<Failure, DashboardSnapshot>(
            NetworkFailure(),
          ),
        );
      },
      build: build,
      act: (DashboardCubit cubit) => cubit.load(),
      expect: () => <Matcher>[
        isA<DashboardState>().having(
          (DashboardState s) => s.status,
          'status',
          DashboardStatus.loading,
        ),
        isA<DashboardState>()
            .having(
              (DashboardState s) => s.status,
              'status',
              DashboardStatus.failure,
            )
            .having(
              (DashboardState s) => s.isBlankFailure,
              'isBlankFailure',
              true,
            ),
      ],
    );
  });

  group('DashboardCubit.changeRange', () {
    blocTest<DashboardCubit, DashboardState>(
      'does nothing when the range is unchanged',
      build: build,
      act: (DashboardCubit cubit) =>
          cubit.changeRange(DateRange.last90Days),
      expect: () => <DashboardState>[],
      verify: (_) => verifyNever(() => getSnapshot(any())),
    );

    blocTest<DashboardCubit, DashboardState>(
      'reloads with the new range',
      setUp: () {
        when(() => getSnapshot(any())).thenAnswer(
          (_) async => Right<Failure, DashboardSnapshot>(
            _snapshot(range: DateRange.last30Days),
          ),
        );
      },
      build: build,
      act: (DashboardCubit cubit) =>
          cubit.changeRange(DateRange.last30Days),
      verify: (_) {
        verify(
          () => getSnapshot(
            const DashboardParams(range: DateRange.last30Days),
          ),
        ).called(1);
      },
    );
  });
}
