import 'package:equatable/equatable.dart';

/// The mini-game types that make up a lesson stage.
enum GameType {
  buildTheLetter,
  letterForms,
  missingBlock,
  listenAndChoose,
  formTheWord,
  listenAndRepeat;

  String get label => switch (this) {
        GameType.buildTheLetter => 'Build the letter',
        GameType.letterForms => 'Letter forms',
        GameType.missingBlock => 'Missing block',
        GameType.listenAndChoose => 'Listen & choose',
        GameType.formTheWord => 'Form the word',
        GameType.listenAndRepeat => 'Listen & repeat',
      };

  String get arabicLabel => switch (this) {
        GameType.buildTheLetter => 'بناء الحرف',
        GameType.letterForms => 'أشكال الحرف',
        GameType.missingBlock => 'المكعّب الناقص',
        GameType.listenAndChoose => 'اسمع واختَر',
        GameType.formTheWord => 'كوّن الكلمة',
        GameType.listenAndRepeat => 'اسمع وكرّر',
      };
}

/// A playable mini-game bound to one Arabic letter.
class Game extends Equatable {
  const Game({
    required this.id,
    required this.type,
    required this.letter,
    required this.level,
    this.isUnlocked = false,
    this.mediaUrl,
  });

  final String id;
  final GameType type;

  /// The Arabic letter this game teaches.
  final String letter;

  final int level;
  final bool isUnlocked;

  /// Firebase Storage download URL for the game's audio or artwork.
  final String? mediaUrl;

  @override
  List<Object?> get props =>
      <Object?>[id, type, letter, level, isUnlocked, mediaUrl];
}
