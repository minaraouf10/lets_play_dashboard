import 'package:flutter/material.dart';

/// Design tokens ported 1:1 from the Let's Play dashboard stylesheet.
///
/// Each constant mirrors a CSS custom property so the Flutter build and the
/// original web mock stay visually in lockstep.
abstract final class AppColors {
  // --- Brand ---------------------------------------------------------------
  /// `--cobalt: #1E37E0`
  static const Color cobalt = Color(0xFF1E37E0);

  /// `--cobalt-deep: #1226A6`
  static const Color cobaltDeep = Color(0xFF1226A6);

  /// `--coral: #EE4D5A`
  static const Color coral = Color(0xFFEE4D5A);

  /// `--gold: #FFC81F`
  static const Color gold = Color(0xFFFFC81F);

  /// `--tangerine: #F2913A`
  static const Color tangerine = Color(0xFFF2913A);

  /// `--green: #1FB584`
  static const Color green = Color(0xFF1FB584);

  // --- Surfaces & text -----------------------------------------------------
  /// `--canvas: #EEF1FF`
  static const Color canvas = Color(0xFFEEF1FF);

  /// `--card: #FFFFFF`
  static const Color card = Color(0xFFFFFFFF);

  /// `--ink: #141A3C`
  static const Color ink = Color(0xFF141A3C);

  /// `--muted: #5C6390`
  static const Color muted = Color(0xFF5C6390);

  /// `--line: #E3E7F7`
  static const Color line = Color(0xFFE3E7F7);

  /// Track / empty-state fill used by bars, gauges and tiles (`#EEF1FB`).
  static const Color track = Color(0xFFEEF1FB);

  /// Secondary label tone used for Arabic sub-captions (`#9AA0C4`).
  static const Color subtleLabel = Color(0xFF9AA0C4);

  /// Idle alphabet tile glyph colour (`#B7BDDD`).
  static const Color tileIdle = Color(0xFFB7BDDD);

  /// Text colour riding on top of the gold pill (`#4A3A02`).
  static const Color onGold = Color(0xFF4A3A02);

  /// Positive-delta foreground (`#0F8F66`).
  static const Color deltaUp = Color(0xFF0F8F66);

  /// Positive-delta background — `rgba(31,181,132,.14)`.
  static const Color deltaUpSurface = Color(0x241FB584);

  /// Halo around the "live" status dot — `rgba(31,181,132,.16)`.
  static const Color liveDotHalo = Color(0x291FB584);

  // --- Shadows -------------------------------------------------------------
  /// `--shadow` — the two-part LEGO-brick lift used by cards.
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

  /// `--shadow-sm` — the lighter variant used by chips and mastered tiles.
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
