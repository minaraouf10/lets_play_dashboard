import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/count_up_text.dart';
import '../../domain/entities/dashboard_metric.dart';

/// `.card.kpi` — eyebrow, counted-up value, delta badge, and the accent bar
/// pinned flush along the card's bottom edge.
///
/// This builds its own surface rather than reusing `BrickCard`, because the
/// `.barline` has to bleed past the card's padding to the very edge — which is
/// what `position:absolute; left:0; right:0; bottom:0` does in the source.
class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.metric,
    required this.accent,
    super.key,
  });

  final DashboardMetric metric;

  /// Drives the studs and the bottom `.barline`.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppDimens.cardRadius),
            border: Border.all(color: AppColors.line),
            boxShadow: AppColors.shadow,
          ),
          // `.kpi { overflow:hidden }` — keeps the barline inside the radius.
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.cardRadius),
            child: Stack(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.cardPaddingHorizontal,
                    AppDimens.cardPaddingTop,
                    AppDimens.cardPaddingHorizontal,
                    AppDimens.cardPaddingBottom + AppDimens.kpiBarlineHeight,
                  ),
                  child: _Body(metric: metric),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: AppDimens.kpiBarlineHeight,
                    color: accent.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -9,
          left: AppDimens.studInsetKpi,
          child: _Studs(color: accent),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.metric});

  final DashboardMetric metric;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          metric.kind.label.toUpperCase(),
          style: AppTypography.cardEyebrow,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        Text(
          metric.kind.arabicLabel,
          style: AppTypography.cardEyebrowArabic,
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 14),
        // Flexible so the value row gives up height when a KPI row is
        // equalised by IntrinsicHeight; FittedBox then scales the numeral
        // down rather than the Column overflowing.
        Flexible(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CountUpText(
                    value: metric.value,
                    style: AppTypography.kpiValue,
                  ),
                ),
              ),
              if (metric.kind.unit != null) ...<Widget>[
                const SizedBox(width: 4),
                Text(metric.kind.unit!, style: AppTypography.kpiUnit),
              ],
            ],
          ),
        ),
        const SizedBox(height: 9),
        _Footer(metric: metric),
      ],
    );
  }
}

/// `.kpi .foot` — the delta badge plus its supporting caption.
class _Footer extends StatelessWidget {
  const _Footer({required this.metric});

  final DashboardMetric metric;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.deltaUpSurface,
            borderRadius: BorderRadius.circular(AppDimens.pillRadius),
          ),
          child: Text(
            '${metric.isPositive ? '▲' : '▼'} '
            '${metric.changePercent.abs().round()}%',
            style: AppTypography.delta.copyWith(
              color: metric.isPositive ? AppColors.deltaUp : AppColors.coral,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            metric.caption,
            style: AppTypography.kpiFooter,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// `.card .studs` for KPI cards — the nubs take the card's accent colour.
class _Studs extends StatelessWidget {
  const _Studs({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _Stud(color: color),
        const SizedBox(width: AppDimens.studGap),
        _Stud(color: color),
      ],
    );
  }
}

class _Stud extends StatelessWidget {
  const _Stud({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.studWidth,
      height: AppDimens.studHeight,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(6),
          bottomLeft: Radius.circular(3),
          bottomRight: Radius.circular(3),
        ),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 3,
          decoration: const BoxDecoration(
            color: Color(0x1A000000),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(3),
              bottomRight: Radius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}
