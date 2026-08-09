import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// `.head` — a section title/caption pair with an optional coloured pill
/// pushed to the far end.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.caption,
    this.captionIsArabic = false,
    this.pill,
    super.key,
  });

  final String title;
  final String? caption;

  /// Renders the caption right-to-left, mirroring `dir="rtl" lang="ar"`.
  final bool captionIsArabic;

  final Widget? pill;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTypography.sectionTitle),
                if (caption != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    caption!,
                    style: AppTypography.sectionCaption,
                    textDirection:
                        captionIsArabic ? TextDirection.rtl : TextDirection.ltr,
                  ),
                ],
              ],
            ),
          ),
          if (pill != null) ...<Widget>[
            const SizedBox(width: 12),
            pill!,
          ],
        ],
      ),
    );
  }
}

/// `.pill` — the small rounded status badge in a section header.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    required this.color,
    this.foregroundColor = Colors.white,
    super.key,
  });

  final String label;
  final Color color;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppDimens.badgeRadius),
      ),
      child: Text(
        label,
        style: AppTypography.pill.copyWith(color: foregroundColor),
        maxLines: 1,
      ),
    );
  }
}

/// `.card h3` + `.card .h3ar` — the uppercase eyebrow above a KPI value and
/// its Arabic translation.
class CardEyebrow extends StatelessWidget {
  const CardEyebrow({
    required this.label,
    required this.arabicLabel,
    super.key,
  });

  final String label;
  final String arabicLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppTypography.cardEyebrow),
        const SizedBox(height: 1),
        Text(
          arabicLabel,
          style: AppTypography.cardEyebrowArabic,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}

/// The `.legend` row beneath a chart.
class ChartLegend extends StatelessWidget {
  const ChartLegend({required this.entries, super.key});

  final List<({Color color, String label})> entries;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: <Widget>[
          for (final ({Color color, String label}) entry in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: entry.color,
                    borderRadius: BorderRadius.circular(3),
                    border: entry.color == AppColors.track
                        ? Border.all(color: AppColors.line)
                        : null,
                  ),
                ),
                const SizedBox(width: 6),
                Text(entry.label, style: AppTypography.legend),
              ],
            ),
        ],
      ),
    );
  }
}
