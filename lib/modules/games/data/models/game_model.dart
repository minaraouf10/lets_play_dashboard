import '../../domain/entities/game.dart';

/// Firestore/JSON representation of a [Game].
class GameModel extends Game {
  const GameModel({
    required super.id,
    required super.type,
    required super.letter,
    required super.level,
    super.isUnlocked,
    super.mediaUrl,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'] as String? ?? '',
      type: _typeFromKey(json['type'] as String?),
      letter: json['letter'] as String? ?? '',
      level: (json['level'] as num?)?.toInt() ?? 1,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      mediaUrl: json['mediaUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type.name,
        'letter': letter,
        'level': level,
        'isUnlocked': isUnlocked,
        'mediaUrl': mediaUrl,
      };

  static GameType _typeFromKey(String? key) => GameType.values.firstWhere(
        (GameType type) => type.name == key,
        orElse: () => GameType.buildTheLetter,
      );
}
