enum GameMode { twoPlayers, vsAi }

enum AiLevel { easy, medium, hard }

extension AiLevelLabel on AiLevel {
  String get label => switch (this) {
        AiLevel.easy => 'Facile',
        AiLevel.medium => 'Moyen',
        AiLevel.hard => 'Difficile',
      };
}