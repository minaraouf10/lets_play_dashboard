import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/lesson_stage.dart';

/// One labelled, animated progress track per lesson stage.
class StageCompletionList extends StatelessWidget {
  const StageCompletionList({
    required this.stages,
    required this.colors,
    super.key,
  });

  final List<LessonStage> stages;

  /// One colour per stage; cycles when shorter than [stages].
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < stages.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 11),
            _StageRow(
              stage: stages[i],
              color: colors[i % colors.length],
            ),
          ],
        ],
      ),
    );
  }
}

/// A stage's name and percentage, above its full-width track.
class _StageRow extends StatelessWidget {
  const _StageRow({required this.stage, required this.color});

  final LessonStage stage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: stage.name),
                    const TextSpan(text: '  '),
                    TextSpan(
                      text: stage.arabicName,
                      style: AppTypography.stageNameArabic,
                    ),
                  ],
                ),
                style: AppTypography.stageName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              Formatters.percent(stage.completionPercent),
              style: AppTypography.stagePercent.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _Track(fraction: stage.completionFraction, color: color),
      ],
    );
  }
}

/// A rounded rail whose coloured fill animates out to its target width.
class _Track extends StatelessWidget {
  const _Track({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool animate = !MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.trackRadius),
      child: Container(
        height: AppDimens.trackHeight,
        color: AppColors.track,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: animate ? 0 : fraction, end: fraction),
            duration: animate ? AppDurations.trackFill : Duration.zero,
            curve: const Cubic(0.2, 0.7, 0.2, 1),
            builder: (BuildContext context, double value, Widget? _) =>
                FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                height: AppDimens.trackHeight,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius:
                      BorderRadius.circular(AppDimens.trackRadius),
                ),
                // Repeating pale stripes along the fill, giving the bar the
                // look of studded bricks laid end to end.
                child: CustomPaint(
                  painter: const _StripePainter(),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  const _StripePainter();

  static const double _stripeWidth = 6;
  static const double _period = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (double x = 0; x < size.width; x += _period) {
      // Trim the last stripe so it never paints past the fill's right edge.
      final double width = math.min(_stripeWidth, size.width - x);
      canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StripePainter oldDelegate) => false;
}
