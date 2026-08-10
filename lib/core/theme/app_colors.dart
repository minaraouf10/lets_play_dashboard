import 'package:flutter/material.dart';

/// The dashboard's colour palette.
///
/// Every colour the app paints is named here, so a brand change is a single
/// edit rather than a search for hex literals.
abstract final class AppColors {
  // --- Brand ---------------------------------------------------------------
  static const Color cobalt = Color(0xFF1E37E0);

  /// Darker cobalt, used for borders on cobalt-filled surfaces.
  static const Color cobaltDeep = Color(0xFF1226A6);

  static const Color coral = Color(0xFFEE4D5A);

  static const Color gold = Color(0xFFFFC81F);

  static const Color tangerine = Color(0xFFF2913A);

  static const Color green = Color(0xFF1FB584);

  // --- Surfaces & text -----------------------------------------------------
  /// Page background.
  static const Color canvas = Color(0xFFEEF1FF);

  /// Card background.
  static const Color card = Color(0xFFFFFFFF);

  /// Primary text.
  static const Color ink = Color(0xFF141A3C);

  /// Secondary text and captions.
  static const Color muted = Color(0xFF5C6390);

  /// Hairline borders and dividers.
  static const Color line = Color(0xFFE3E7F7);

  /// Track / empty-state fill used by bars, gauges and tiles.
  static const Color track = Color(0xFFEEF1FB);

  /// Tertiary label tone, used for Arabic sub-captions and axis ticks.
  static const Color subtleLabel = Color(0xFF9AA0C4);

  /// Glyph colour for a letter tile that is not yet mastered.
  static const Color tileIdle = Color(0xFFB7BDDD);

  /// Text colour riding on top of the gold pill, for contrast.
  static const Color onGold = Color(0xFF4A3A02);

  /// Foreground of a positive change badge.
  static const Color deltaUp = Color(0xFF0F8F66);

  /// Background of a positive change badge — green at 14% opacity.
  static const Color deltaUpSurface = Color(0x241FB584);

  /// Halo around the "live" status dot — green at 16% opacity.
  static const Color liveDotHalo = Color(0x291FB584);

  // --- Shadows -------------------------------------------------------------
  /// The two-part brick lift used by cards: a tight contact shadow plus a
  /// wide, soft ambient one.
  static const List<BoxShadow> shadow = <BoxShadow>[
    BoxShadow(
      color: Color(0x1A1226A6),
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x731226A6),
      offset: Offset(0, 14),
      blurRadius: 30,
      spreadRadius: -18,
    ),
  ];

  /// Lighter variant of [shadow], used by chips and mastered tiles.
  static const List<BoxShadow> shadowSm = <BoxShadow>[
    BoxShadow(
      color: Color(0x141226A6),
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x661226A6),
      offset: Offset(0, 8),
      blurRadius: 18,
      spreadRadius: -14,
    ),
  ];

  // --- Background wash -----------------------------------------------------
  /// Cobalt bloom anchored at the top-right of the canvas.
  static const Color canvasGlowCobalt = Color(0x1A1E37E0);

  /// Tangerine bloom anchored at the bottom-left of the canvas.
  static const Color canvasGlowTangerine = Color(0x1AF2913A);
}
