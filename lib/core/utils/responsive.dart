import 'package:flutter/widgets.dart';

import '../theme/app_dimens.dart';

/// The three layout bands the stylesheet's media queries define.
enum ScreenSize { mobile, tablet, desktop }

/// Resolves the active [ScreenSize] and the column span each card should take.
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  ScreenSize get screenSize {
    final double width = screenWidth;
    if (width <= AppDimens.breakpointMobile) return ScreenSize.mobile;
    if (width <= AppDimens.breakpointTablet) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  bool get isMobile => screenSize == ScreenSize.mobile;
  bool get isTablet => screenSize == ScreenSize.tablet;
  bool get isDesktop => screenSize == ScreenSize.desktop;

  /// Picks a value per band, falling back to the desktop value.
  T responsive<T>({required T desktop, T? tablet, T? mobile}) =>
      switch (screenSize) {
        ScreenSize.mobile => mobile ?? tablet ?? desktop,
        ScreenSize.tablet => tablet ?? desktop,
        ScreenSize.desktop => desktop,
      };

  /// `.wrap { padding: 22px clamp(14px,3vw,34px) 40px }`
  double get pagePadding => (screenWidth * 0.03).clamp(14.0, 34.0);
}

/// Translates a desktop 12-column span into the span for the current band,
/// following the `@media` rules in the source stylesheet.
int resolveColumnSpan({
  required int desktopSpan,
  required ScreenSize size,
}) {
  const int totalColumns = 12;
  return switch (size) {
    ScreenSize.desktop => desktopSpan,
    // `@media (max-width:1020px)`: 3/4 → 6, 6/8 → 12.
    ScreenSize.tablet => desktopSpan <= 4 ? 6 : totalColumns,
    // `@media (max-width:560px)`: everything becomes full width.
    ScreenSize.mobile => totalColumns,
  };
}
