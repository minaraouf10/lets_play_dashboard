import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/theme/app_colors.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_metric.dart';
import 'package:lets_play_dashboard/modules/learning/presentation/widgets/kpi_card.dart';

void main() {
  group('KpiCard', () {
    testWidgets('renders the metric label, Arabic label and delta', (
      WidgetTester tester,
    ) async {
      const DashboardMetric metric = DashboardMetric(
        kind: MetricKind.learners,
        value: 12480,
        changePercent: 12,
        caption: 'vs previous period',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: KpiCard(metric: metric, accent: AppColors.cobalt),
            ),
          ),
        ),
      );

      expect(find.text('LEARNERS'), findsOneWidget);
      expect(find.text('عدد المستخدمين'), findsOneWidget);
      expect(find.text('▲ 12%'), findsOneWidget);
      expect(find.text('vs previous period'), findsOneWidget);
    });

    testWidgets('counts the value up to its target', (
      WidgetTester tester,
    ) async {
      const DashboardMetric metric = DashboardMetric(
        kind: MetricKind.lessonsCompleted,
        value: 86300,
        changePercent: 18,
        caption: '2.4k / day avg',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: KpiCard(metric: metric, accent: AppColors.coral),
            ),
          ),
        ),
      );

      // Let the count-up animation run to completion.
      await tester.pumpAndSettle();

      expect(find.text('86,300'), findsOneWidget);
    });
  });
}
