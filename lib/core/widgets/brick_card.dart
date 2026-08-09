import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// The `.card` surface: rounded white panel, hairline border, layered shadow,
/// and the two LEGO studs poking out of its top edge.
///
/// The studs sit above the card's own bounds, so the widget renders them in an
/// overflowing [Stack] with `clipBehavior: Clip.none` — matching `top:-9px`.
class BrickCard extends StatelessWidget {
  const BrickCard({
    required this.child,
    this.studColor,
    this.studInset = AppDimens.studInsetSection,
    this.padding,
    super.key,
  });

  final Widget child;

  /// Colour of the two studs. When null, no studs are drawn.
  final Color? studColor;

  /// `left` offset of the stud pair — 20px on KPI cards, 24px on sections.
  final double studInset;

  final EdgeInsetsGeometry? padding;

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
          child: Padding(
            padding: padding ??
                const EdgeInsets.fromLTRB(
                  AppDimens.cardPaddingHorizontal,
                  AppDimens.cardPaddingTop,
                  AppDimens.cardPaddingHorizontal,
                  AppDimens.cardPaddingBottom,
                ),
            child: child,
          ),
        ),
        if (studColor != null)
          Positioned(
            top: -9,
            left: studInset,
            child: _Studs(color: studColor!),
          ),
      ],
    );
  }
}

/// `.card .studs` — two nubs with an inset bottom shadow.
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
      // `inset 0 -3px 0 rgba(0,0,0,.10)` — a darker lip along the bottom.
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
