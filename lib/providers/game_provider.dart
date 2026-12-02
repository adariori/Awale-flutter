import 'dart:async';

import 'package:flutter/foundation.dart';

import '../logic/ai_player.dart';
import '../logic/game_rules.dart';
import '../models/game_config.dart';
import '../models/game_state.dart';
import '../services/sound_service.dart';

/// Fait le lien entre la logique (GameRules) et l'interface.
/// Le joueur humain est toujours le joueur 0 en mode contre l'IA.
class GameProvider extends ChangeNotifier {
  GameProvider({required SoundService sound}) : _sound = sound;

  final SoundService _sound;

  GameState _state = GameState.initial();
  final List<GameState> _history = [];
  GameMode _mode = GameMode.twoPlayers;
  AiLevel _level = AiLevel.medium;
  AiPlayer? _ai;
  bool _aiThinking = false;
  int? _lastMove;
  int _lastCapture = 0;
  String? _message;
  int _token = 0; // invalide les coups d'IA en attente quand on relance une partie
  bool _disposed = false;

  // ---------- Lecture (pour l'UI) ----------
  GameState get state => _state;
  List<int> get pits => _state.pits;
  List<int> get scores => _state.scores;
  int get currentPlayer => _state.currentPlayer;
  GameMode get mode => _mode;
  bool get isAiThinking => _aiThinking;
  bool get isGameOver => GameRules.isGameOver(_state);
  int get winner => GameRules.winner(_state); // -1 = égalité
  int? get lastMove => _lastMove;
  int get lastCapture => _lastCapture; // graines capturées au dernier coup
  String? get message => _message; // erreur à afficher (ex. SnackBar)
  bool get canUndo => _history.isNotEmpty && !_aiThinking;

  String playerName(int p) {
    if (_mode == GameMode.vsAi) return p == 0 ? 'Vous' : 'IA';
    return 'Joueur ${p + 1}';
  }

  String get statusText {
    if (isGameOver) {
      final w = winner;
      if (w == -1) return 'Égalité !';
      if (_mode == GameMode.vsAi) return w == 0 ? 'Vous avez gagné !' : "L'IA a gagné";
      return 'Victoire de ${playerName(w)} !';
    }
    if (_aiThinking) return "L'IA réfléchit…";
    if (_mode == GameMode.vsAi) return 'Votre tour';
    return 'Au tour de ${playerName(currentPlayer)}';
  }

  // ---------- Actions ----------
  void startNewGame({
    GameMode mode = GameMode.twoPlayers,
    AiLevel level = AiLevel.medium,
  }) {
    _token++;
    _mode = mode;
    _level = level;
    _ai = mode == GameMode.vsAi ? AiPlayer(level) : null;
    _state = GameState.initial();
    _history.clear();
    _aiThinking = false;
    _lastMove = null;
    _lastCapture = 0;
    _message = null;
    _notify();
  }

  void restart() => startNewGame(mode: _mode, level: _level);

  /// À appeler quand le joueur appuie sur un trou.
  void onPitTapped(int pit) {
    if (isGameOver || _aiThinking) return;
    if (_mode == GameMode.vsAi && _state.currentPlayer != 0) return;

    if (!GameRules.isValidMove(_state, pit)) {
      _message = _explainInvalid(pit);
      _sound.play(SoundEffect.error);
      _notify();
      return;
    }

    _message = null;
    _apply(pit);
    _notify();
    unawaited(_maybePlayAi());
  }

  void undo() {
    if (!canUndo) return;
    do {
      _state = _history.removeLast();
    } while (_mode == GameMode.vsAi &&
        _state.currentPlayer != 0 &&
        _history.isNotEmpty);
    _lastMove = null;
    _lastCapture = 0;
    _message = null;
    _notify();
  }

  // ---------- Interne ----------
  void _apply(int pit) {
    final before = _state;
    final after = GameRules.playMove(before, pit);
    final player = before.currentPlayer;
    final gained = after.scores[player] - before.scores[player];

    _history.add(before);
    _state = after;
    _lastMove = pit;
    _lastCapture = gained;

    _sound.play(gained > 0 ? SoundEffect.capture : SoundEffect.sow);
    if (GameRules.isGameOver(_state)) {
      _sound.play(SoundEffect.gameOver);
    }
  }

  Future<void> _maybePlayAi() async {
    if (_mode != GameMode.vsAi || isGameOver || _state.currentPlayer != 1) {
      return;
    }
    final token = _token;
    _aiThinking = true;
    _notify();

    // Petite pause pour que le coup du joueur reste visible.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_disposed || token != _token) return;

    final move = _ai!.chooseMove(_state);
    if (move >= 0) _apply(move);
    _aiThinking = false;
    _notify();
  }

  String _explainInvalid(int pit) {
    if (pit ~/ 6 != _state.currentPlayer) return "Ce n'est pas votre côté.";
    if (_state.pits[pit] == 0) return 'Ce trou est vide.';
    return "Coup interdit : vous devez nourrir l'adversaire.";
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}