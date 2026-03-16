enum GameType { twoPlayer, threePlayer, fourPlayer }

class GameRecord {
  final String id;
  final GameType gameType;
  final List<String> winnerIds;
  final List<String> loserIds;
  final DateTime playedAt;
  final String? notes;
  final String? breakerId; // who broke
  final String? teamAName; // 4-player team names
  final String? teamBName;
  final Map<String, List<int>>? ballAssignments; // 3-player: playerId -> ball numbers
  final bool isRanked;

  GameRecord({
    required this.id,
    this.gameType = GameType.twoPlayer,
    List<String>? winnerIds,
    List<String>? loserIds,
    String? winnerId,
    String? loserId,
    DateTime? playedAt,
    this.notes,
    this.breakerId,
    this.teamAName,
    this.teamBName,
    this.ballAssignments,
    this.isRanked = false,
  })  : winnerIds = winnerIds ?? (winnerId != null ? [winnerId] : []),
        loserIds = loserIds ?? (loserId != null ? [loserId] : []),
        playedAt = playedAt ?? DateTime.now();

  // Backward compat helpers
  String get winnerId => winnerIds.first;
  String get loserId => loserIds.first;

  Map<String, dynamic> toJson() => {
        'id': id,
        'gameType': gameType.name,
        'winnerIds': winnerIds,
        'loserIds': loserIds,
        'playedAt': playedAt.toIso8601String(),
        'notes': notes,
        'breakerId': breakerId,
        'teamAName': teamAName,
        'teamBName': teamBName,
        'ballAssignments': ballAssignments?.map(
          (k, v) => MapEntry(k, v),
        ),
        'isRanked': isRanked,
      };

  factory GameRecord.fromJson(Map<String, dynamic> json) {
    // Handle old format (single winnerId/loserId) and new format (lists)
    List<String> winnerIds;
    List<String> loserIds;

    if (json.containsKey('winnerIds')) {
      winnerIds = (json['winnerIds'] as List).cast<String>();
    } else {
      winnerIds = [json['winnerId'] as String];
    }

    if (json.containsKey('loserIds')) {
      loserIds = (json['loserIds'] as List).cast<String>();
    } else {
      loserIds = [json['loserId'] as String];
    }

    final typeStr = json['gameType'] as String? ?? 'twoPlayer';
    final gameType = GameType.values.firstWhere(
      (t) => t.name == typeStr,
      orElse: () => GameType.twoPlayer,
    );

    Map<String, List<int>>? ballAssignments;
    if (json['ballAssignments'] != null) {
      ballAssignments = (json['ballAssignments'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as List).cast<int>()),
      );
    }

    return GameRecord(
      id: json['id'] as String,
      gameType: gameType,
      winnerIds: winnerIds,
      loserIds: loserIds,
      playedAt: DateTime.parse(json['playedAt'] as String),
      notes: json['notes'] as String?,
      breakerId: json['breakerId'] as String?,
      teamAName: json['teamAName'] as String?,
      teamBName: json['teamBName'] as String?,
      ballAssignments: ballAssignments,
      isRanked: json['isRanked'] as bool? ?? false,
    );
  }

  /// Check if a player was involved in this game
  bool involvedPlayer(String playerId) =>
      winnerIds.contains(playerId) || loserIds.contains(playerId);

  /// Check if player won
  bool playerWon(String playerId) => winnerIds.contains(playerId);
}
