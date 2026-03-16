import 'dart:math';
import '../models/player.dart';
import '../models/game_record.dart';

class MmrChange {
  final String playerId;
  final double oldMmr;
  final double newMmr;
  final double delta;

  MmrChange({
    required this.playerId,
    required this.oldMmr,
    required this.newMmr,
  }) : delta = newMmr - oldMmr;
}

class MmrService {
  static const double _baseK = 32.0;
  static const double _placementMultiplier = 2.0;
  static const int _placementGames = 3;
  static const double _mmrFloor = 100.0;
  static const double _upsetThreshold = 200.0;
  static const double _upsetBonus = 8.0;

  /// Get the game mode multiplier for MMR changes.
  /// 1v1 = full weight, Cutthroat = 0.75, Teams = 0.5
  static double _gameModeFactor(GameType gameType) {
    switch (gameType) {
      case GameType.twoPlayer:
        return 1.0;
      case GameType.threePlayer:
        return 0.75;
      case GameType.fourPlayer:
        return 0.5;
    }
  }

  /// Calculate expected score using Elo formula.
  static double _expectedScore(double playerMmr, double opponentMmr) {
    return 1.0 / (1.0 + pow(10.0, (opponentMmr - playerMmr) / 400.0));
  }

  /// Calculate MMR changes for all players in a game.
  /// Returns a list of MmrChange objects for each player involved.
  static List<MmrChange> calculateMmrChanges({
    required List<Player> winners,
    required List<Player> losers,
    required GameType gameType,
  }) {
    final changes = <MmrChange>[];
    final modeFactor = _gameModeFactor(gameType);

    // Calculate average MMR for each side
    final avgWinnerMmr =
        winners.map((p) => p.mmr).reduce((a, b) => a + b) / winners.length;
    final avgLoserMmr =
        losers.map((p) => p.mmr).reduce((a, b) => a + b) / losers.length;

    // Calculate changes for winners
    for (final winner in winners) {
      final k = _effectiveK(winner, modeFactor);
      final expected = _expectedScore(winner.mmr, avgLoserMmr);
      var mmrDelta = k * (1.0 - expected);

      // Upset bonus: extra MMR if you beat someone much higher rated
      if (avgLoserMmr - winner.mmr >= _upsetThreshold) {
        mmrDelta += _upsetBonus;
      }

      final newMmr = max(_mmrFloor, winner.mmr + mmrDelta);
      changes.add(MmrChange(
        playerId: winner.id,
        oldMmr: winner.mmr,
        newMmr: newMmr,
      ));
    }

    // Calculate changes for losers
    for (final loser in losers) {
      final k = _effectiveK(loser, modeFactor);
      final expected = _expectedScore(loser.mmr, avgWinnerMmr);
      final mmrDelta = k * (0.0 - expected);

      final newMmr = max(_mmrFloor, loser.mmr + mmrDelta);
      changes.add(MmrChange(
        playerId: loser.id,
        oldMmr: loser.mmr,
        newMmr: newMmr,
      ));
    }

    return changes;
  }

  /// Get effective K-factor considering placement phase and game mode.
  static double _effectiveK(Player player, double modeFactor) {
    var k = _baseK * modeFactor;
    if (player.rankedGamesPlayed < _placementGames) {
      k *= _placementMultiplier;
    }
    return k;
  }

  /// Get ranked players sorted by MMR descending (only placed players).
  static List<Player> getRankings(List<Player> players) {
    final placed = players.where((p) => p.isPlaced).toList();
    placed.sort((a, b) => b.mmr.compareTo(a.mmr));
    return placed;
  }

  /// Get the 1-indexed rank for a player, or null if unplaced.
  static int? getRankForPlayer(String playerId, List<Player> players) {
    final rankings = getRankings(players);
    for (var i = 0; i < rankings.length; i++) {
      if (rankings[i].id == playerId) return i + 1;
    }
    return null;
  }
}
