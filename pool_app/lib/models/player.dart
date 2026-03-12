class Player {
  final String id;
  String name;
  int iconCodePoint; // Material icon codepoint for their retro avatar
  final DateTime createdAt;

  Player({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconCodePoint': iconCodePoint,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as String,
        name: json['name'] as String,
        iconCodePoint: json['iconCodePoint'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
