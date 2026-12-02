import 'dart:math';

import '../models/game_config.dart';
import '../models/game_state.dart';
import 'game_rules.dart';

/// IA de l'Awalé.
/// - Facile    : coup au hasard
/// - Moyen     : Minimax profondeur 2
/// - Difficile : Minimax profondeur 6 avec élagage alpha-bêta
class AiPlayer {
  AiPlayer(this.level, {Random? random}) : _rng = random ?? Random();

  final AiLevel level;
  final Random _rng;

  static const int _inf = 1 << 20;

  /// Renvoie l'indice du trou à jouer, ou -1 s'il n'y a aucun coup.
  int chooseMove(GameState state) {
    final moves = GameRules.validMoves(state);
    if (moves.isEmpty) return -1;
    if (moves.length == 1) return moves.first;

    switch (level) {
      case AiLevel.easy:
        return moves[_rng.nextInt(moves.length)];
      case AiLevel.medium:
        return _bestMove(state, moves, 2);
      case AiLevel.hard:
        return _bestMove(state, moves, 6);
    }
  }

  int _bestMove(GameState state, List<int> moves, int depth) {
    final me = state.currentPlayer;
    var bestScore = -_inf;
    final best = <int>[];

    for (final move in moves) {
      final next = GameRules.playMove(state, move);
      final score = _minimax(next, depth - 1, -_inf, _inf, me);
      if (score > bestScore) {
        bestScore = score;
        best
          ..clear()
          ..add(move);
      } else if (score == bestScore) {
        best.add(move);
      }
    }
    // Tirage au sort parmi les meilleurs coups : l'IA est moins prévisible.
    return best[_rng.nextInt(best.length)];
  }

  int _minimax(GameState s, int depth, int alpha, int beta, int me) {
    if (depth == 0 || GameRules.isGameOver(s)) return _evaluate(s, me);

    final moves = GameRules.validMoves(s);
    if (moves.isEmpty) return _evaluate(s, me);

    if (s.currentPlayer == me) {
      var best = -_inf;
      for (final m in moves) {
        final v = _minimax(GameRules.playMove(s, m), depth - 1, alpha, beta, me);
        best = max(best, v);
        alpha = max(alpha, best);
        if (beta <= alpha) break;
      }
      return best;
    } else {
      var best = _inf;
      for (final m in moves) {
        final v = _minimax(GameRules.playMove(s, m), depth - 1, alpha, beta, me);
        best = min(best, v);
        beta = min(beta, best);
        if (beta <= alpha) break;
      }
      return best;
    }
  }

  int _evaluate(GameState s, int me) {
    final opp = 1 - me;
    var value = (s.scores[me] - s.scores[opp]) * 10;

    if (GameRules.isGameOver(s)) {
      final w = GameRules.winner(s);
      if (w == me) {
        value += 1000;
      } else if (w == opp) {
        value -= 1000;
      }
      return value;
    }

    // Avoir plus de graines de son côté = plus de mobilité.
    value += _seedsOnSide(s, me) - _seedsOnSide(s, opp);
    return value;
  }

  int _seedsOnSide(GameState s, int player) {
    var sum = 0;
    for (var i = player * 6; i < player * 6 + 6; i++) {
      sum += s.pits[i];
    }
    return sum;
  }
}