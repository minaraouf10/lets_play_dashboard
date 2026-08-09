/// Spacing, radii and breakpoint constants lifted from the stylesheet.
abstract final class AppDimens {
  /// `--r: 18px` — the card corner radius.
  static const double cardRadius = 18;

  /// `.chip` pill radius (`999px` in CSS, capped for Flutter).
  static const double pillRadius = 999;

  /// `.pill` badge radius — 12px.
  static const double badgeRadius = 12;

  /// `.track` / `.fill` radius — 8px.
  static const double trackRadius = 8;

  /// `.tile` radius — 12px.
  static const double tileRadius = 12;

  /// `.grid { gap:16px }`
  static const double gridGap = 16;

  /// `.card { padding:18px 18px 16px }`
  static const double cardPaddingHorizontal = 18;
  static const double cardPaddingTop = 18;
  static const double cardPaddingBottom = 16;

  /// `.wrap { max-width:1240px }`
  static const double maxContentWidth = 1240;

  /// `.track { height:16px }`
  static const double trackHeight = 16;

  /// `.barline { height:6px }`
  static const double kpiBarlineHeight = 6;

  /// `.card .studs i` — the LEGO nub above each card.
  static const double studWidth = 20;
  static const double studHeight = 11;
  static const double studGap = 12;

  /// `.card .studs { left:20px }` for KPI cards, `24px` for sections.
  static const double studInsetKpi = 20;
  static const double studInsetSection = 24;

  /// `@media (max-width:1020px)` — collapses 3/4-wide columns to halves.
  static const double breakpointTablet = 1020;

  /// `@media (max-width:560px)` — collapses everything to a single column.
  static const double breakpointMobile = 560;
}

/// Animation durations, mirroring the timings in the page's script.
abstract final class AppDurations {
  /// `countUp` duration — 1100ms.
  static const Duration countUp = Duration(milliseconds: 1100);

  /// `.fill { transition: width 1.1s }`
  static const Duration trackFill = Duration(milliseconds: 1100);

  /// Line-draw and gauge sweep — 1300ms.
  static const Duration chartDraw = Duration(milliseconds: 1300);

  /// Bar grow — 900ms with a 90ms per-index stagger.
  static const Duration barGrow = Duration(milliseconds: 900);
  static const Duration barStagger = Duration(milliseconds: 90);

  /// `.rise` entrance — 500ms with a 60ms stagger capped at six items.
  static const Duration rise = Duration(milliseconds: 500);
  static const Duration riseStagger = Duration(milliseconds: 60);
  static const int riseStaggerCap = 6;

  /// Delay before the completion tracks start filling.
  static const Duration trackFillDelay = Duration(milliseconds: 120);
}
