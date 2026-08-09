import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import 'lets_play_logo.dart';

/// `header.top` — the logo/word-mark block on one side and the status chips,
/// including the range selector, on the other.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    required this.range,
    required this.onRangeChanged,
    required this.isSampleData,
    super.key,
  });

  final DateRange range;
  final ValueChanged<DateRange> onRangeChanged;
  final bool isSampleData;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Wrap(
        spacing: 18,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: <Widget>[
          const _Brand(),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const _LiveChip(),
              _RangeChip(range: range, onChanged: onRangeChanged),
              if (isSampleData)
                const _Chip(
                  background: AppColors.cobalt,
                  borderColor: AppColors.cobaltDeep,
                  child: Text(
                    'Sample dataset',
                    style: TextStyle(
                      fontFamily: AppTypography.body,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// `.brand` — logo plus the two-line word-mark.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const LetsPlayLogo(size: 56),
        const SizedBox(width: 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text.rich(
                const TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: "Let's Play "),
                    TextSpan(
                      text: '·',
                      style: TextStyle(color: AppColors.cobalt),
                    ),
                    TextSpan(text: ' Impact Dashboard'),
                  ],
                ),
                style: AppTypography.brandTitle,
                maxLines: 2,
              ),
              const SizedBox(height: 3),
              // Sourced from AppConstants so the tagline has one home.
              const Text(
                AppConstants.tagline,
                style: AppTypography.brandSubtitle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// `.chip` — the pill container shared by every header chip.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.child,
    this.background = AppColors.card,
    this.borderColor = AppColors.line,
  });

  final Widget child;
  final Color background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimens.pillRadius),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: AppColors.shadowSm,
      ),
      child: child,
    );
  }
}

/// `.chip` with the pulsing green status dot.
class _LiveChip extends StatelessWidget {
  const _LiveChip();

  @override
  Widget build(BuildContext context) {
    return const _Chip(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StatusDot(),
          SizedBox(width: 8),
          Text('Live pilot data', style: AppTypography.chip),
        ],
      ),
    );
  }
}

/// The `.dot` with its `box-shadow: 0 0 0 4px rgba(31,181,132,.16)` halo.
class _StatusDot extends StatelessWidget {
  const _StatusDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: const BoxDecoration(
        color: AppColors.green,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(color: AppColors.liveDotHalo, spreadRadius: 4),
        ],
      ),
    );
  }
}

/// `label.chip` wrapping the date-range `<select>`.
class _RangeChip extends StatelessWidget {
  const _RangeChip({required this.range, required this.onChanged});

  final DateRange range;
  final ValueChanged<DateRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Chip(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.calendar_today_outlined,
            size: 15,
            color: AppColors.muted,
          ),
          const SizedBox(width: 8),
          DropdownButtonHideUnderline(
            child: DropdownButton<DateRange>(
              value: range,
              isDense: true,
              borderRadius: BorderRadius.circular(AppDimens.badgeRadius),
              style: AppTypography.chip,
              icon: const Icon(Icons.expand_more_rounded, size: 18),
              onChanged: (DateRange? next) {
                if (next != null) onChanged(next);
              },
              items: <DropdownMenuItem<DateRange>>[
                for (final DateRange option in DateRange.values)
                  DropdownMenuItem<DateRange>(
                    value: option,
                    child: Text(option.label, style: AppTypography.chip),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The page `footer` — two muted notes separated across the full width.
class DashboardFooter extends StatelessWidget {
  const DashboardFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 26),
      padding: const EdgeInsets.only(top: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        children: <Widget>[
          const Text(
            'Figures shown are an illustrative sample dataset for '
            'demonstration.',
            style: AppTypography.footer,
          ),
          Text.rich(
            const TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: AppConstants.appName,
                  style: TextStyle(
                    color: AppColors.cobalt,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: ' — building Arabic literacy, one brick at a time.',
                ),
              ],
            ),
            style: AppTypography.footer,
          ),
        ],
      ),
    );
  }
}
