@Tags(<String>['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/theme/app_colors.dart';
import 'package:lets_play_dashboard/core/theme/app_dimens.dart';
import 'package:lets_play_dashboard/core/theme/app_theme.dart';
import 'package:lets_play_dashboard/modules/learning/domain/usecases/get_dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/cubit/dashboard_cubit.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/dashboard_body.dart';
import 'package:mocktail/mocktail.dart';

import 'support/sample_snapshot.dart';

class _MockGetDashboardSnapshot extends Mock implements GetDashboardSnapshot {}

class _MockWatchDashboardSnapshot extends Mock
    implements WatchDashboardSnapshot {}

class _MockRefreshDashboard extends Mock implements RefreshDashboard {}

/// Captures the full dashboard as a golden image.
///
/// Run with `flutter test --update-goldens test/golden_capture_test.dart` to
/// regenerate `test/goldens/dashboard.png` after an intentional visual change.
void main() {
  testWidgets('dashboard golden', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1320, 2400);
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
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: BlocProvider<DashboardCubit>.value(
          value: cubit,
          child: Scaffold(
            backgroundColor: AppColors.canvas,
            body: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimens.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(34, 22, 34, 40),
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
          ),
        ),
      ),
    );

    // Let the count-ups, chart sweeps and bar growth finish.
    await tester.pumpAndSettle(const Duration(seconds: 3));

    await expectLater(
      find.byType(DashboardBody),
      matchesGoldenFile('goldens/dashboard.png'),
    );
  });
}
