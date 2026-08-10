import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/count_up_text.dart';

/// A radial gauge: a muted track ring under a rounded progress ring that
/// sweeps clockwise from 12 o'clock, with the value centred inside.
class AccuracyGauge extends StatefulWidget {
  const AccuracyGauge({
    required this.percent,
    this.color = AppColors.green,
    this.size = 180,
    super.key,
  });

  /// Accuracy from 0 to 100.
  final double percent;

  final Color color;
  final double size;

  @override
  State<AccuracyGauge> createState() => _AccuracyGaugeState();
}

class _AccuracyGaugeState extends State<AccuracyGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.chartDraw,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant AccuracyGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percent != widget.percent &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) => CustomPaint(
          painter: _GaugePainter(
            fraction: (widget.percent / 100).clamp(0.0, 1.0) *
                const Cubic(0.2, 0.7, 0.2, 1).transform(_controller.value),
            color: widget.color,
          ),
          child: child,
        ),
        child: Center(
          child: CountUpText(
            value: widget.percent.round(),
            suffix: '%',
            style: AppTypography.gaugeValue.copyWith(color: widget.color),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({required this.fraction, required this.color});

  /// How much of the ring is filled, 0–1.
  final double fraction;
  final Color color;

  /// Ring thickness as a fraction of the widget's size, so the gauge scales
  /// proportionally at any diameter.
  static const double _strokeRatio = 16 / 200;

  /// Ring radius as a fraction of the widget's size.
  static const double _radiusRatio = 78 / 200;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centre = size.center(Offset.zero);
    final double radius = size.shortestSide * _radiusRatio;
    final double strokeWidth = size.shortestSide * _strokeRatio;

    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..color = AppColors.track
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (fraction <= 0) return;

    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      // Start the sweep at 12 o'clock rather than 3 o'clock.
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.fraction != fraction || old.color != color;
}
