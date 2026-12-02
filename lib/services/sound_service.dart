import 'package:audioplayers/audioplayers.dart';

enum SoundEffect { sow, capture, error, gameOver }

class SoundService {
  bool enabled = true;

  final Map<SoundEffect, AudioPlayer> _players = {};

  static const Map<SoundEffect, String> _files = {
    SoundEffect.sow: 'sounds/sow.mp3',
    SoundEffect.capture: 'sounds/capture.mp3',
    SoundEffect.error: 'sounds/error.mp3',
    SoundEffect.gameOver: 'sounds/game_over.mp3',
  };

  Future<void> play(SoundEffect effect) async {
    if (!enabled) return;
    try {
      final player = _players.putIfAbsent(effect, () => AudioPlayer());
      await player.stop();
      await player.play(AssetSource(_files[effect]!));
    } catch (_) {
      // Un son manquant ou un lecteur indisponible ne doit jamais faire planter le jeu.
    }
  }

  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
  }
}