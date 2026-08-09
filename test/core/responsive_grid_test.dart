import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/utils/responsive.dart';

void main() {
  group('resolveColumnSpan', () {
    test('desktop keeps the authored span', () {
      expect(
        resolveColumnSpan(desktopSpan: 3, size: ScreenSize.desktop),
        3,
      );
      expect(
        resolveColumnSpan(desktopSpan: 8, size: ScreenSize.desktop),
        8,
      );
    });

    test('tablet collapses .col-3/.col-4 to half width', () {
      // `@media (max-width:1020px) { .col-3, .col-4 { span 6 } }`
      expect(resolveColumnSpan(desktopSpan: 3, size: ScreenSize.tablet), 6);
      expect(resolveColumnSpan(desktopSpan: 4, size: ScreenSize.tablet), 6);
    });

    test('tablet collapses .col-6/.col-8 to full width', () {
      // `@media (max-width:1020px) { .col-6, .col-8 { span 12 } }`
      expect(resolveColumnSpan(desktopSpan: 6, size: ScreenSize.tablet), 12);
      expect(resolveColumnSpan(desktopSpan: 8, size: ScreenSize.tablet), 12);
    });

    test('mobile makes every card full width', () {
      // `@media (max-width:560px) { .col-3, .col-4 { span 12 } }`
      for (final int span in <int>[3, 4, 6, 8]) {
        expect(
          resolveColumnSpan(desktopSpan: span, size: ScreenSize.mobile),
          12,
        );
      }
    });
  });

  group('ResponsiveContext', () {
    Future<ScreenSize> sizeAt(WidgetTester tester, double width) async {
      late ScreenSize resolved;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: Size(width, 900)),
          child: Builder(
            builder: (BuildContext context) {
              resolved = context.screenSize;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return resolved;
    }

    testWidgets('classifies widths against the stylesheet breakpoints', (
      WidgetTester tester,
    ) async {
      expect(await sizeAt(tester, 480), ScreenSize.mobile);
      expect(await sizeAt(tester, 560), ScreenSize.mobile);
      expect(await sizeAt(tester, 561), ScreenSize.tablet);
      expect(await sizeAt(tester, 1020), ScreenSize.tablet);
      expect(await sizeAt(tester, 1021), ScreenSize.desktop);
      expect(await sizeAt(tester, 1440), ScreenSize.desktop);
    });

    testWidgets('page padding follows clamp(14px, 3vw, 34px)', (
      WidgetTester tester,
    ) async {
      Future<double> paddingAt(double width) async {
        late double padding;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: Size(width, 900)),
            child: Builder(
              builder: (BuildContext context) {
                padding = context.pagePadding;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        return padding;
      }

      expect(await paddingAt(320), 14);
      expect(await paddingAt(800), closeTo(24, 0.01));
      expect(await paddingAt(2000), 34);
    });
  });
}
