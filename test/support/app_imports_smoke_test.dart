// Verifies the barrel is usable on its own: this file imports nothing else,
// so every symbol below must come from app_imports.dart.
import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/constants/app_constants.dart';
import 'package:lets_play_dashboard/core/errors/failures.dart';
import 'package:lets_play_dashboard/core/theme/app_colors.dart';
import 'package:lets_play_dashboard/core/theme/app_dimens.dart';
import 'package:lets_play_dashboard/core/utils/formatters.dart';
import 'package:lets_play_dashboard/core/widgets/brick_card.dart';
import 'package:lets_play_dashboard/modules/authentication/domain/entities/app_user.dart';
import 'package:lets_play_dashboard/modules/games/domain/entities/game.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_metric.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/learning/domain/usecases/get_dashboard_snapshot.dart';
import 'package:lets_play_dashboard/modules/settings/domain/entities/app_settings.dart';

void main() {
  test('barrel exposes core types', () {
    // Theme + constants
    expect(AppColors.cobalt, isA<Color>());
    expect(AppConstants.arabicAlphabet, hasLength(28));
    expect(AppDimens.cardRadius, 18);

    // Errors + functional types
    const Failure failure = NetworkFailure();
    final Either<Failure, int> either = const Right<Failure, int>(1);
    expect(failure, isA<Failure>());
    expect(either.isRight(), isTrue);

    // Utils
    expect(Formatters.thousands(12480), '12,480');
  });

  test('barrel exposes domain entities and use-case params', () {
    const metric = DashboardMetric(
      kind: MetricKind.learners,
      value: 10,
      changePercent: 5,
      caption: 'x',
    );
    expect(metric.kind.label, 'Learners');
    expect(const DashboardParams().range, DateRange.last90Days);
    expect(UserRole.administrator.canViewDashboard, isTrue);
    expect(GameType.buildTheLetter.label, 'Build the letter');
    expect(const AppSettings().themeMode, AppThemeMode.system);
  });

  testWidgets('barrel exposes widgets and Flutter itself', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: BrickCard(child: Text('ok'))),
      ),
    );
    expect(find.text('ok'), findsOneWidget);
  });
}
