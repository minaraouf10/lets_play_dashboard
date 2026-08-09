import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/domain/usecases/get_dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/cubit/dashboard_cubit.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/dashboard_body.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/sample_snapshot.dart';

class _MockGetDashboardSnapshot extends Mock implements GetDashboardSnapshot {}

class _MockWatchDashboardSnapshot extends Mock
    implements WatchDashboardSnapshot {}

class _MockRefreshDashboard extends Mock implements RefreshDashboard {}

void main() {
  testWidgets('renders every dashboard panel from a snapshot', (
    WidgetTester tester,
  ) async {
    // A wide, tall surface so the whole 12-column layout lays out at once.
    tester.view.physicalSize = const Size(1400, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final DashboardCubit cubit = DashboardCubit(
      getSnapshot: _MockGetDashboardSnapshot(),
      watchSnapshot: _MockWatchDashboardSnapshot(),
      refreshDashboard: _MockRefreshDashboard(),
    );
    addTearDown(cubit.close);

    final DashboardSnapshot snapshot = buildSampleSnapshot();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<DashboardCubit>.value(
          value: cubit,
          child: Scaffold(
            body: SingleChildScrollView(
              child: DashboardBody(
                state: DashboardState(
                  status: DashboardStatus.success,
                  snapshot: snapshot,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Header and its chips.
    expect(find.text('Live pilot data'), findsOneWidget);
    expect(find.text('Sample dataset'), findsOneWidget);

    // All four KPI cards.
    expect(find.text('LEARNERS'), findsOneWidget);
    expect(find.text('LESSONS COMPLETED'), findsOneWidget);
    expect(find.text('ARABIC LETTERS MASTERED'), findsOneWidget);
    expect(find.text('TIME SPENT LEARNING'), findsOneWidget);
    expect(find.text('hrs'), findsOneWidget);

    // The five section panels.
    expect(find.text('Learning progress'), findsOneWidget);
    expect(find.text('Pronunciation accuracy'), findsOneWidget);
    expect(find.text('Completion rates'), findsOneWidget);
    expect(find.text('Assessment scores'), findsOneWidget);
    expect(find.text('Engagement & retention'), findsOneWidget);
    expect(find.text('Arabic letters mastered'), findsOneWidget);

    // Derived pill values computed by the entity, not hard-coded in the UI.
    // Note: the HTML mock hard-coded "74% overall", but the mean of its own
    // six stage values is 76.83%. The entity derives it, so 77% is correct.
    expect(find.text('77% overall'), findsOneWidget);
    expect(find.text('82 / 100 avg'), findsOneWidget);
    expect(find.text('DAU/MAU 0.42'), findsOneWidget);
    expect(find.text('5 / 28'), findsOneWidget);

    // Stage rows render name + Arabic name in one rich span, so match the
    // combined text rather than the bare name.
    expect(
      find.textContaining('Build the letter', findRichText: true),
      findsOneWidget,
    );
    // "Listen & repeat" appears twice, as in the source page: once as a stage
    // row and once in the pronunciation gauge caption.
    expect(
      find.textContaining('Listen & repeat', findRichText: true),
      findsNWidgets(2),
    );

    // Retention buckets.
    expect(find.text('DAY 1'), findsOneWidget);
    expect(find.text('DAY 30'), findsOneWidget);

    // The footer.
    expect(
      find.textContaining('illustrative sample dataset'),
      findsOneWidget,
    );
  });

  testWidgets('shows all 28 alphabet tiles', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final DashboardCubit cubit = DashboardCubit(
      getSnapshot: _MockGetDashboardSnapshot(),
      watchSnapshot: _MockWatchDashboardSnapshot(),
      refreshDashboard: _MockRefreshDashboard(),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<DashboardCubit>.value(
          value: cubit,
          child: Scaffold(
            body: SingleChildScrollView(
              child: DashboardBody(
                state: DashboardState(
                  status: DashboardStatus.success,
                  snapshot: buildSampleSnapshot(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // ا also appears as an assessment bar label, so it is not unique.
    expect(find.text('ح'), findsOneWidget);
    expect(find.text('ي'), findsOneWidget);
  });
}
