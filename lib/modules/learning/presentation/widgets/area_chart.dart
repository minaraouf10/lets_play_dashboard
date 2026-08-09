import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/engagement_stats.dart';

/// Port of the page's `area()` helper: a gridded area chart with a drawn-on
/// stroke, gradient fill, and a white-cored dot at every sample.
class AreaChart extends StatefulWidget {
  const AreaChart({
    required this.points,
    required this.color,
    required this.maxY,
    this.bottomPadding = 26,
    this.leftPadding = 34,
    this.height = 240,
    this.showDots = true,
    super.key,
  });

  final List<TimeSeriesPoint> points;
  final Color color;

  /// Upper bound of the y-axis, matching the `max` option in the source.
  final double maxY;

  final double bottomPadding;
  final double leftPadding;
  final double height;
  final bool showDots;

  @override
  State<AreaChart> createState() => _AreaChartState();
}

class _AreaChartState extends State<AreaChart>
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
  void didUpdateWidget(covariant AreaChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points &&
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
    if (widget.points.isEmpty) return SizedBox(height: widget.height);

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) => CustomPaint(
          painter: _AreaChartPainter(
            points: widget.points,
            color: widget.color,
            maxY: widget.maxY,
            progress: Curves.easeOut.transform(_controller.value),
            leftPadding: widget.leftPadding,
            bottomPadding: widget.bottomPadding,
            showDots: widget.showDots,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({
    required this.points,
    required this.color,
    required this.maxY,
    required this.progress,
    required this.leftPadding,
    required this.bottomPadding,
    required this.showDots,
    required this.textDirection,
  });

  final List<TimeSeriesPoint> points;
  final Color color;
  final double maxY;
  final double progress;
  final double leftPadding;
  final double bottomPadding;
  final bool showDots;
  final TextDirection textDirection;

  static const double _rightPadding = 14;
  static const double _topPadding = 14;
  static const int _gridLines = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final double innerWidth = size.width - leftPadding - _rightPadding;
    final double innerHeight = size.height - _topPadding - bottomPadding;
    if (innerWidth <= 0 || innerHeight <= 0) return;

    double xAt(int i) =>
        leftPadding + (points.length == 1 ? 0 : innerWidth * (i / (points.length - 1)));
    double yAt(double v) =>
        _topPadding + innerHeight * (1 - (v / maxY).clamp(0.0, 1.0));

    _paintGrid(canvas, size, innerHeight);
    _paintYAxisLabels(canvas, innerHeight);

    final Path stroke = Path();
    for (int i = 0; i < points.length; i++) {
      final Offset p = Offset(xAt(i), yAt(points[i].value));
      i == 0 ? stroke.moveTo(p.dx, p.dy) : stroke.lineTo(p.dx, p.dy);
    }

    _paintFill(canvas, stroke, xAt, innerHeight);
    _paintStroke(canvas, stroke);
    if (showDots) _paintDots(canvas, xAt, yAt);
    _paintXAxisLabels(canvas, size, xAt);
  }

  void _paintGrid(Canvas canvas, Size size, double innerHeight) {
    final Paint grid = Paint()
      ..color = AppColors.track
      ..strokeWidth = 1;

    for (int g = 0; g <= _gridLines; g++) {
      final double y = _topPadding + innerHeight * g / _gridLines;
      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - _rightPadding, y),
        grid,
      );
    }
  }

  void _paintYAxisLabels(Canvas canvas, double innerHeight) {
    for (int k = 0; k <= _gridLines; k++) {
      final double value = maxY * (_gridLines - k) / _gridLines;
      final TextPainter painter = _textPainter(
        Formatters.compactThousands(value.round()),
        AppTypography.axis,
      );
      painter.paint(
        canvas,
        Offset(
          leftPadding - 8 - painter.width,
          _topPadding + innerHeight * k / _gridLines - painter.height / 2,
        ),
      );
    }
  }

  /// The area under the curve, filled with the same vertical gradient the
  /// source builds in `<defs>` (28% → 2% opacity).
  void _paintFill(
    Canvas canvas,
    Path stroke,
    double Function(int) xAt,
    double innerHeight,
  ) {
    final double baseline = _topPadding + innerHeight;
    final Path fill = Path.from(stroke)
      ..lineTo(xAt(points.length - 1), baseline)
      ..lineTo(xAt(0), baseline)
      ..close();

    final Paint paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          color.withValues(alpha: 0.28 * progress),
          color.withValues(alpha: 0.02 * progress),
        ],
      ).createShader(
        Rect.fromLTWH(0, _topPadding, xAt(points.length - 1), innerHeight),
      );

    canvas.drawPath(fill, paint);
  }

  /// Draws the stroke progressively, mirroring the `strokeDashoffset` reveal.
  void _paintStroke(Canvas canvas, Path stroke) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final PathMetric metric in stroke.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress),
        paint,
      );
    }
  }

  void _paintDots(
    Canvas canvas,
    double Function(int) xAt,
    double Function(double) yAt,
  ) {
    final Paint core = Paint()..color = Colors.white;
    final Paint ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (int i = 0; i < points.length; i++) {
      // Each dot appears as the stroke sweeps past it.
      final double threshold =
          points.length == 1 ? 0 : i / (points.length - 1);
      if (progress < threshold) continue;

      final Offset centre = Offset(xAt(i), yAt(points[i].value));
      canvas.drawCircle(centre, 4.5, core);
      canvas.drawCircle(centre, 4.5, ring);
    }
  }

  void _paintXAxisLabels(
    Canvas canvas,
    Size size,
    double Function(int) xAt,
  ) {
    for (int i = 0; i < points.length; i++) {
      final String label = points[i].label;
      if (label.isEmpty) continue;

      final TextPainter painter =
          _textPainter(label, AppTypography.graphLabel);
      painter.paint(
        canvas,
        Offset(xAt(i) - painter.width / 2, size.height - painter.height - 2),
      );
    }
  }

  TextPainter _textPainter(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
      )..layout();

  @override
  bool shouldRepaint(covariant _AreaChartPainter old) =>
      old.progress != progress ||
      old.points != points ||
      old.color != color ||
      old.maxY != maxY;
}
