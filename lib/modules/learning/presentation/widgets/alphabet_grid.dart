import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/letter_mastery.dart';

/// `.alpha` — the 7-column, right-to-left grid of Arabic letters, with
/// mastered tiles filled in brand colours and carrying a highlight dot.
class AlphabetGrid extends StatelessWidget {
  const AlphabetGrid({
    required this.letters,
    required this.masteredColors,
    super.key,
  });

  final List<LetterMastery> letters;

  /// Colour cycle applied to mastered tiles, in mastery order.
  final List<Color> masteredColors;

  static const int _columns = AppConstants.alphabetGridColumns;
  static const double _spacing = 7;

  @override
  Widget build(BuildContext context) {
    final int rowCount = (letters.length / _columns).ceil();

    // Built from Rows rather than a shrink-wrapped GridView: the grid sits
    // inside an IntrinsicHeight (see ResponsiveGrid) and a lazy viewport
    // cannot report intrinsic dimensions.
    return Directionality(
      // The source sets `direction:rtl` on the grid so ا lands top-right.
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          children: <Widget>[
            for (int row = 0; row < rowCount; row++) ...<Widget>[
              if (row > 0) const SizedBox(height: _spacing),
              Row(
                children: <Widget>[
                  for (int col = 0; col < _columns; col++) ...<Widget>[
                    if (col > 0) const SizedBox(width: _spacing),
                    Expanded(child: _cellAt(row * _columns + col)),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// A tile, or an invisible spacer when the last row is short.
  Widget _cellAt(int index) {
    if (index >= letters.length) {
      return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
    }

    final LetterMastery letter = letters[index];
    // Mastered tiles take the next colour in the cycle, so the palette reads
    // across unlocked letters only.
    final int masteredIndex = letters
        .take(index)
        .where((LetterMastery l) => l.isMastered)
        .length;

    return AspectRatio(
      aspectRatio: 1,
      child: _LetterTile(
        letter: letter,
        color: letter.isMastered
            ? masteredColors[masteredIndex % masteredColors.length]
            : null,
      ),
    );
  }
}

/// `.tile` / `.tile.on` — an idle or mastered letter square.
class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter, this.color});

  final LetterMastery letter;

  /// Fill colour when mastered; null renders the idle style.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final bool isMastered = color != null;

    return Semantics(
      label: isMastered
          ? 'Letter ${letter.letter}, mastered'
          : 'Letter ${letter.letter}, not yet mastered',
      child: Container(
        decoration: BoxDecoration(
          color: color ?? AppColors.track,
          borderRadius: BorderRadius.circular(AppDimens.tileRadius),
          boxShadow: isMastered ? AppColors.shadowSm : null,
        ),
        child: Stack(
          children: <Widget>[
            Center(
              child: Text(
                letter.letter,
                style: AppTypography.alphabetTile.copyWith(
                  color: isMastered ? Colors.white : AppColors.tileIdle,
                ),
              ),
            ),
            // `.tile.on::after` — the small gloss dot in the leading corner.
            if (isMastered)
              const PositionedDirectional(
                top: 5,
                start: 6,
                child: _GlossDot(),
              ),
          ],
        ),
      ),
    );
  }
}

class _GlossDot extends StatelessWidget {
  const _GlossDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
    );
  }
}
