import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font families and the named text styles used across the dashboard.
///
/// `display` maps to the CSS `--display` stack (Baloo 2) and `body` to
/// `--body` (Cairo).
abstract final class AppTypography {
  /// `--display: "Baloo 2"` — numerals, headlines and pills.
  static const String display = 'Baloo2';

  /// `--body: "Cairo"` — labels, captions and Arabic copy.
  static const String body = 'Cairo';

  /// `.brand h1` — clamp(20px, 2.4vw, 27px), weight 800.
  static const TextStyle brandTitle = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 27,
    height: 1,
    letterSpacing: -0.4,
    color: AppColors.ink,
  );

  /// `.brand .sub` — 12.5px, weight 600.
  static const TextStyle brandSubtitle = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// `.card h3` — uppercase 12.5px tracking .06em.
  static const TextStyle cardEyebrow = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 12.5,
    letterSpacing: 0.75,
    color: AppColors.muted,
  );

  /// `.card .h3ar` — the Arabic sub-label under each eyebrow.
  static const TextStyle cardEyebrowArabic = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.subtleLabel,
  );

  /// `.kpi .num` — clamp(30px, 3.6vw, 40px), weight 800.
  static const TextStyle kpiValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 40,
    height: 1,
    letterSpacing: -1,
    color: AppColors.ink,
  );

  /// `.kpi .unit` — the trailing "hrs" suffix.
  static const TextStyle kpiUnit = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: AppColors.muted,
  );

  /// `.kpi .foot` — the caption under each KPI value.
  static const TextStyle kpiFooter = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// `.delta` — the ▲ 12% badge.
  static const TextStyle delta = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w800,
    fontSize: 12,
    height: 1.2,
  );

  /// `.head .big` — section headline.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w700,
    fontSize: 17,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );

  /// `.head .cap` — section caption.
  static const TextStyle sectionCaption = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// `.pill` — the coloured status badge in a section header.
  static const TextStyle pill = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 15,
    color: Colors.white,
  );

  /// `.chip` — header chips.
  static const TextStyle chip = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.ink,
  );

  /// `.stage .name` — completion-stage label.
  static const TextStyle stageName = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 13,
    color: AppColors.ink,
  );

  /// `.stage .name .ar` — Arabic stage label.
  static const TextStyle stageNameArabic = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.subtleLabel,
  );

  /// `.stage .pct` — percentage readout beside a track.
  static const TextStyle stagePercent = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 14,
  );

  /// `.gauge-num` — the large radial-gauge value.
  static const TextStyle gaugeValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 40,
    height: 1,
    letterSpacing: -1,
    color: AppColors.green,
  );

  /// `.gauge-sub` — caption beneath the gauge.
  static const TextStyle gaugeCaption = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// `.legend` — chart legend entries.
  static const TextStyle legend = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.muted,
  );

  /// `.ret .b .v` — retention bucket value.
  static const TextStyle retentionValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 22,
    height: 1,
  );

  /// `.ret .b .k` — retention bucket key (DAY 1 / DAY 7 / DAY 30).
  static const TextStyle retentionKey = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 11,
    letterSpacing: 0.33,
    color: AppColors.muted,
  );

  /// `.tile` — alphabet tile glyph.
  static const TextStyle alphabetTile = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 20,
  );

  /// `.alpha-foot` — footer row under the alphabet grid.
  static const TextStyle alphabetFooter = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.muted,
  );

  /// `.axis` — numeric axis ticks.
  static const TextStyle axis = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 11,
    color: AppColors.subtleLabel,
  );

  /// `.glabel` — categorical labels along the x-axis.
  static const TextStyle graphLabel = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 11,
    color: AppColors.subtleLabel,
  );

  /// Value printed above each assessment bar.
  static const TextStyle barValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 14,
    color: AppColors.ink,
  );

  /// Arabic letter printed under each assessment bar.
  static const TextStyle barLabel = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: AppColors.muted,
  );

  /// `footer` — page footer copy.
  static const TextStyle footer = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.muted,
  );
}
