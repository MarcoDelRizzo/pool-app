import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../models/player.dart';
import '../models/game_record.dart';

class StorageService extends ChangeNotifier {
  List<Player> _players = [];
  List<GameRecord> _games = [];
  bool _loaded = false;

  List<Player> get players => List.unmodifiable(_players);
  List<GameRecord> get games => List.unmodifiable(_games);
  bool get loaded => _loaded;

  // --- File paths ---

  Future<File> get _playerFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/pool_hall_players.json');
  }

  Future<File> get _gameFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/pool_hall_games.json');
  }

  // --- Load ---

  Future<void> load() async {
    if (_loaded) return;
    try {
      final pFile = await _playerFile;
      if (await pFile.exists()) {
        final data = jsonDecode(await pFile.readAsString()) as List;
        _players = data
            .map((e) => Player.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final gFile = await _gameFile;
      if (await gFile.exists()) {
        final data = jsonDecode(await gFile.readAsString()) as List;
        _games = data
            .map((e) => GameRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // First launch or corrupt data — start fresh
    }
    _loaded = true;
    notifyListeners();
  }

  // --- Save ---

  Future<void> _savePlayers() async {
    final file = await _playerFile;
    await file.writeAsString(jsonEncode(_players.map((p) => p.toJson()).toList()));
  }

  Future<void> _saveGames() async {
    final file = await _gameFile;
    await file.writeAsString(jsonEncode(_games.map((g) => g.toJson()).toList()));
  }

  // --- Player CRUD ---

  Future<void> addPlayer(Player player) async {
    _players.add(player);
    await _savePlayers();
    notifyListeners();
  }

  Future<void> updatePlayer(Player player) async {
    final idx = _players.indexWhere((p) => p.id == player.id);
    if (idx != -1) {
      _players[idx] = player;
      await _savePlayers();
      notifyListeners();
    }
  }

  Future<void> deletePlayer(String playerId) async {
    _players.removeWhere((p) => p.id == playerId);
    _games.removeWhere((g) => g.involvedPlayer(playerId));
    await _savePlayers();
    await _saveGames();
    notifyListeners();
  }

  Player? getPlayer(String id) {
    try {
      return _players.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- Game logging ---

  Future<void> logGame(GameRecord game) async {
    _games.add(game);
    await _saveGames();
    notifyListeners();
  }

  Future<void> deleteGame(String gameId) async {
    _games.removeWhere((g) => g.id == gameId);
    await _saveGames();
    notifyListeners();
  }

  // --- MMR helpers ---

  Future<void> updatePlayerMmr(String playerId, double newMmr, {bool incrementRankedGames = true}) async {
    final idx = _players.indexWhere((p) => p.id == playerId);
    if (idx != -1) {
      _players[idx].mmr = newMmr;
      if (incrementRankedGames) {
        _players[idx].rankedGamesPlayed++;
      }
      await _savePlayers();
      notifyListeners();
    }
  }

  List<Player> getRankedPlayers() {
    final placed = _players.where((p) => p.isPlaced).toList();
    placed.sort((a, b) => b.mmr.compareTo(a.mmr));
    return placed;
  }

  int? getRankForPlayer(String playerId) {
    final ranked = getRankedPlayers();
    for (var i = 0; i < ranked.length; i++) {
      if (ranked[i].id == playerId) return i + 1;
    }
    return null;
  }

  int rankedWinsForPlayer(String playerId) =>
      _games.where((g) => g.isRanked && g.winnerIds.contains(playerId)).length;

  int rankedLossesForPlayer(String playerId) =>
      _games.where((g) => g.isRanked && g.loserIds.contains(playerId)).length;

  int casualWinsForPlayer(String playerId) =>
      _games.where((g) => !g.isRanked && g.winnerIds.contains(playerId)).length;

  int casualLossesForPlayer(String playerId) =>
      _games.where((g) => !g.isRanked && g.loserIds.contains(playerId)).length;

  // --- Stats helpers ---

  List<GameRecord> gamesForPlayer(String playerId) {
    return _games
        .where((g) => g.involvedPlayer(playerId))
        .toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
  }

  int winsForPlayer(String playerId) =>
      _games.where((g) => g.winnerIds.contains(playerId)).length;

  int lossesForPlayer(String playerId) =>
      _games.where((g) => g.loserIds.contains(playerId)).length;

  int totalGamesForPlayer(String playerId) =>
      gamesForPlayer(playerId).length;

  double winRateForPlayer(String playerId) {
    final total = totalGamesForPlayer(playerId);
    if (total == 0) return 0;
    return winsForPlayer(playerId) / total;
  }

  // Head-to-head: counts games where both players were involved and on opposite sides
  int winsAgainst(String playerId, String opponentId) => _games
      .where((g) =>
          g.winnerIds.contains(playerId) && g.loserIds.contains(opponentId))
      .length;

  int lossesAgainst(String playerId, String opponentId) => _games
      .where((g) =>
          g.winnerIds.contains(opponentId) && g.loserIds.contains(playerId))
      .length;

  Map<String, ({int wins, int losses})> headToHeadMap(String playerId) {
    final map = <String, ({int wins, int losses})>{};
    for (final game in gamesForPlayer(playerId)) {
      final isWin = game.winnerIds.contains(playerId);
      // All opponents in this game
      final opponentIds = isWin ? game.loserIds : game.winnerIds;
      for (final opponentId in opponentIds) {
        final current = map[opponentId] ?? (wins: 0, losses: 0);
        if (isWin) {
          map[opponentId] = (wins: current.wins + 1, losses: current.losses);
        } else {
          map[opponentId] = (wins: current.wins, losses: current.losses + 1);
        }
      }
    }
    return map;
  }

  // --- Export / Import ---

  /// Builds the full export JSON string
  String exportToJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'players': _players.map((p) => p.toJson()).toList(),
      'games': _games.map((g) => g.toJson()).toList(),
    });
  }

  /// Share export file via OS share sheet
  Future<void> exportAndShare() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/pool_hall_export.json');
    await file.writeAsString(exportToJson());
    await Share.shareXFiles([XFile(file.path)],
        text: 'Pool Hall data export');
  }

  /// Import from a user-picked JSON file
  Future<bool> importFromFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    try {
      final content = await File(result.files.single.path!).readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;

      final importedPlayers = (data['players'] as List)
          .map((e) => Player.fromJson(e as Map<String, dynamic>))
          .toList();
      final importedGames = (data['games'] as List)
          .map((e) => GameRecord.fromJson(e as Map<String, dynamic>))
          .toList();

      // Merge: add players that don't exist yet, replace ones that do
      for (final player in importedPlayers) {
        final idx = _players.indexWhere((p) => p.id == player.id);
        if (idx == -1) {
          _players.add(player);
        } else {
          _players[idx] = player;
        }
      }

      // Merge games: add games with new IDs
      final existingIds = _games.map((g) => g.id).toSet();
      for (final game in importedGames) {
        if (!existingIds.contains(game.id)) {
          _games.add(game);
        }
      }

      await _savePlayers();
      await _saveGames();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
