import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/letter_mastery.dart';

/// A bar chart whose bars grow up in sequence, each finished with a white
/// "stud" across its shoulder, a value above and a letter below.
class AssessmentBarChart extends StatefulWidget {
  const AssessmentBarChart({
    required this.scores,
    required this.colors,
    this.height = 240,
    super.key,
  });

  final List<AssessmentScore> scores;

  /// One colour per bar; cycles when shorter than [scores].
  final List<Color> colors;

  final double height;

  @override
  State<AssessmentBarChart> createState() => _AssessmentBarChartState();
}

class _AssessmentBarChartState extends State<AssessmentBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    // Total run = grow duration plus the stagger of the last bar.
    duration: AppDurations.barGrow +
        AppDurations.barStagger * widget.scores.length,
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.scores.isEmpty) return SizedBox(height: widget.height);

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) => CustomPaint(
          painter: _BarChartPainter(
            scores: widget.scores,
            colors: widget.colors,
            progress: _controller.value,
            totalDuration: _controller.duration!,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.scores,
    required this.colors,
    required this.progress,
    required this.totalDuration,
    required this.textDirection,
  });

  final List<AssessmentScore> scores;
  final List<Color> colors;
  final double progress;
  final Duration totalDuration;
  final TextDirection textDirection;

  static const double _leftPadding = 30;
  static const double _rightPadding = 10;
  static const double _topPadding = 14;
  static const double _bottomPadding = 34;
  static const double _maxScore = 100;
  static const int _gridLines = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final double innerWidth = size.width - _leftPadding - _rightPadding;
    final double innerHeight = size.height - _topPadding - _bottomPadding;
    if (innerWidth <= 0 || innerHeight <= 0) return;

    _paintGrid(canvas, size, innerHeight);

    final double slot = innerWidth / scores.length;
    final double barWidth = slot * 0.56;

    for (int i = 0; i < scores.length; i++) {
      _paintBar(
        canvas,
        size,
        index: i,
        centreX: _leftPadding + slot * i + slot / 2,
        barWidth: barWidth,
        innerHeight: innerHeight,
      );
    }
  }

  void _paintGrid(Canvas canvas, Size size, double innerHeight) {
    final Paint grid = Paint()
      ..color = AppColors.track
      ..strokeWidth = 1;

    for (int g = 0; g <= _gridLines; g++) {
      final double y = _topPadding + innerHeight * g / _gridLines;
      canvas.drawLine(
        Offset(_leftPadding, y),
        Offset(size.width - _rightPadding, y),
        grid,
      );

      final TextPainter label = _textPainter(
        '${(_maxScore * (_gridLines - g) / _gridLines).round()}',
        AppTypography.axis,
      );
      label.paint(
        canvas,
        Offset(_leftPadding - 7 - label.width, y - label.height / 2),
      );
    }
  }

  void _paintBar(
    Canvas canvas,
    Size size, {
    required int index,
    required double centreX,
    required double barWidth,
    required double innerHeight,
  }) {
    // Each bar starts [barStagger] later than the one before it.
    final double startFraction =
        (AppDurations.barStagger * index).inMilliseconds /
            totalDuration.inMilliseconds;
    final double spanFraction =
        AppDurations.barGrow.inMilliseconds / totalDuration.inMilliseconds;

    final double local = spanFraction == 0
        ? 1.0
        : ((progress - startFraction) / spanFraction).clamp(0.0, 1.0);
    // Fast out of the gate, gently settling at full height.
    final double eased = const Cubic(0.2, 0.7, 0.2, 1).transform(local);

    final double fullHeight = innerHeight * scores[index].score / _maxScore;
    final double barHeight = fullHeight * eased;
    final double top = _topPadding + innerHeight - barHeight;
    final Color color = colors[index % colors.length];

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centreX - barWidth / 2, top, barWidth, barHeight),
        const Radius.circular(6),
      ),
      Paint()..color = color,
    );

    // The white stud lands only once the bar has finished growing.
    if (local >= 1) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(centreX - barWidth * 0.28, top + 4, barWidth * 0.56, 5),
          const Radius.circular(2.5),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }

    final TextPainter value = _textPainter(
      '${scores[index].score.round()}',
      AppTypography.barValue,
    );
    value.paint(
      canvas,
      Offset(centreX - value.width / 2, top - value.height - 2),
    );

    final TextPainter letter =
        _textPainter(scores[index].letter, AppTypography.barLabel);
    letter.paint(
      canvas,
      Offset(centreX - letter.width / 2, size.height - letter.height - 4),
    );
  }

  TextPainter _textPainter(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
      )..layout();

  @override
  bool shouldRepaint(covariant _BarChartPainter old) =>
      old.progress != progress || old.scores != scores || old.colors != colors;
}
