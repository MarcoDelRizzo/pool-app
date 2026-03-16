class Player {
  final String id;
  String name;
  int iconCodePoint; // Material icon codepoint for their retro avatar
  final DateTime createdAt;
  double mmr;
  int rankedGamesPlayed;

  Player({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    DateTime? createdAt,
    this.mmr = 1000.0,
    this.rankedGamesPlayed = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isPlaced => rankedGamesPlayed >= 3;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconCodePoint': iconCodePoint,
        'createdAt': createdAt.toIso8601String(),
        'mmr': mmr,
        'rankedGamesPlayed': rankedGamesPlayed,
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as String,
        name: json['name'] as String,
        iconCodePoint: json['iconCodePoint'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        mmr: (json['mmr'] as num?)?.toDouble() ?? 1000.0,
        rankedGamesPlayed: (json['rankedGamesPlayed'] as int?) ?? 0,
      );
}
