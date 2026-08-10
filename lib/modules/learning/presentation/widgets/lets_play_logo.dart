import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The Let's Play brick mark: a cobalt brick with two gold studs on top and
/// four coloured tiles inside a gold frame.
class LetsPlayLogo extends StatelessWidget {
  const LetsPlayLogo({this.size = 56, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Let's Play logo",
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: const _LogoPainter(),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  /// The mark is designed on a 100×100 grid; every rectangle below is
  /// expressed in that space and scaled to the requested size.
  static const double _designSize = 100;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide / _designSize;

    void brick(
      double x,
      double y,
      double w,
      double h,
      double r,
      Color color, {
      bool stroke = false,
      double strokeWidth = 0,
    }) {
      final RRect rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x * s, y * s, w * s, h * s),
        Radius.circular(r * s),
      );
      final Paint paint = Paint()..color = color;
      if (stroke) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * s;
      }
      canvas.drawRRect(rect, paint);
    }

    // Two studs on top.
    brick(34, 2, 14, 12, 3, AppColors.gold);
    brick(56, 2, 14, 12, 3, AppColors.gold);

    // Body and its gold inner frame.
    brick(6, 10, 88, 84, 14, AppColors.cobalt);
    brick(12, 16, 76, 72, 10, AppColors.gold, stroke: true, strokeWidth: 4);

    // The four inner tiles.
    brick(20, 24, 26, 24, 4, AppColors.coral);
    brick(50, 24, 26, 24, 4, AppColors.gold);
    brick(20, 52, 26, 24, 4, AppColors.tangerine);
    brick(50, 52, 26, 24, 4, AppColors.coral);
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) => false;
}
