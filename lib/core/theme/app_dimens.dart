/// Spacing, radii and layout breakpoints.
abstract final class AppDimens {
  /// Corner radius of a card.
  static const double cardRadius = 18;

  /// Fully rounded pill radius, used by chips and badges.
  static const double pillRadius = 999;

  /// Corner radius of a status badge.
  static const double badgeRadius = 12;

  /// Corner radius of a progress track and its fill.
  static const double trackRadius = 8;

  /// Corner radius of an alphabet tile.
  static const double tileRadius = 12;

  /// Gap between grid cells, horizontally and vertically.
  static const double gridGap = 16;

  static const double cardPaddingHorizontal = 18;
  static const double cardPaddingTop = 18;
  static const double cardPaddingBottom = 16;

  /// Maximum width of the page content before it stops growing and centres.
  static const double maxContentWidth = 1240;

  /// Height of a completion-rate track.
  static const double trackHeight = 16;

  /// Height of the accent strip along the bottom of a KPI card.
  static const double kpiBarlineHeight = 6;

  // --- Brick studs ---------------------------------------------------------
  /// The nubs that sit on a card's top edge, giving it its brick look.
  static const double studWidth = 20;
  static const double studHeight = 11;
  static const double studGap = 12;

  /// Inset of the stud pair from the card's leading edge.
  static const double studInsetKpi = 20;
  static const double studInsetSection = 24;

  // --- Breakpoints ---------------------------------------------------------
  /// At or below this width, half- and third-width cards become full width.
  static const double breakpointTablet = 1020;

  /// At or below this width, every card is full width.
  static const double breakpointMobile = 560;
}

/// Animation durations and easing timings used across the dashboard.
abstract final class AppDurations {
  /// How long a KPI value takes to count up from zero.
  static const Duration countUp = Duration(milliseconds: 1100);

  /// How long a completion track takes to fill to its target width.
  static const Duration trackFill = Duration(milliseconds: 1100);

  /// Line-draw reveal and radial gauge sweep.
  static const Duration chartDraw = Duration(milliseconds: 1300);

  /// Bar grow, and the delay added per bar so they rise in sequence.
  static const Duration barGrow = Duration(milliseconds: 900);
  static const Duration barStagger = Duration(milliseconds: 90);

  /// Card entrance, and the delay added per card.
  ///
  /// The stagger is capped so a long page does not make later cards wait
  /// noticeably longer than the first few.
  static const Duration rise = Duration(milliseconds: 500);
  static const Duration riseStagger = Duration(milliseconds: 60);
  static const int riseStaggerCap = 6;

  /// Beat before the completion tracks start filling, so the card has settled
  /// into place first.
  static const Duration trackFillDelay = Duration(milliseconds: 120);
}
