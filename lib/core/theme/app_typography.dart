import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font families and the named text styles used across the dashboard.
///
/// Two families carry the whole design: [display] for anything numeric or
/// headline-sized, [body] for everything else including all Arabic copy.
abstract final class AppTypography {
  /// Baloo 2 — numerals, headlines and pills.
  static const String display = 'Baloo2';

  /// Cairo — labels, captions and Arabic copy.
  static const String body = 'Cairo';

  /// The "Let's Play · Impact Dashboard" word-mark.
  static const TextStyle brandTitle = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 27,
    height: 1,
    letterSpacing: -0.4,
    color: AppColors.ink,
  );

  /// The tagline under the word-mark.
  static const TextStyle brandSubtitle = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// The uppercase, letter-spaced label above a KPI value.
  static const TextStyle cardEyebrow = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 12.5,
    letterSpacing: 0.75,
    color: AppColors.muted,
  );

  /// The Arabic sub-label under each eyebrow.
  static const TextStyle cardEyebrowArabic = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.subtleLabel,
  );

  /// The large headline number on a KPI card.
  static const TextStyle kpiValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 40,
    height: 1,
    letterSpacing: -1,
    color: AppColors.ink,
  );

  /// The trailing "hrs" suffix.
  static const TextStyle kpiUnit = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: AppColors.muted,
  );

  /// The caption under each KPI value.
  static const TextStyle kpiFooter = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// The period-over-period change badge, e.g. "▲ 12%".
  static const TextStyle delta = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w800,
    fontSize: 12,
    height: 1.2,
  );

  /// Section headline.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w700,
    fontSize: 17,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );

  /// Section caption.
  static const TextStyle sectionCaption = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// The coloured status badge in a section header.
  static const TextStyle pill = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 15,
    color: Colors.white,
  );

  /// Header chips.
  static const TextStyle chip = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.ink,
  );

  /// Completion-stage label.
  static const TextStyle stageName = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 13,
    color: AppColors.ink,
  );

  /// Arabic stage label.
  static const TextStyle stageNameArabic = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.subtleLabel,
  );

  /// Percentage readout beside a track.
  static const TextStyle stagePercent = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 14,
  );

  /// The large radial-gauge value.
  static const TextStyle gaugeValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 40,
    height: 1,
    letterSpacing: -1,
    color: AppColors.green,
  );

  /// Caption beneath the gauge.
  static const TextStyle gaugeCaption = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5,
    color: AppColors.muted,
  );

  /// Chart legend entries.
  static const TextStyle legend = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.muted,
  );

  /// Retention bucket value.
  static const TextStyle retentionValue = TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: 22,
    height: 1,
  );

  /// Retention bucket key (DAY 1 / DAY 7 / DAY 30).
  static const TextStyle retentionKey = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 11,
    letterSpacing: 0.33,
    color: AppColors.muted,
  );

  /// Alphabet tile glyph.
  static const TextStyle alphabetTile = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w700,
    fontSize: 20,
  );

  /// Footer row under the alphabet grid.
  static const TextStyle alphabetFooter = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.muted,
  );

  /// Numeric axis ticks.
  static const TextStyle axis = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 11,
    color: AppColors.subtleLabel,
  );

  /// Categorical labels along the x-axis.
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

  /// Page footer copy.
  static const TextStyle footer = TextStyle(
    fontFamily: body,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: AppColors.muted,
  );
}
