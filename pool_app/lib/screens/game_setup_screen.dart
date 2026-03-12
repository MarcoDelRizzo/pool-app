import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../models/game_record.dart';
import '../models/player.dart';
import '../services/storage_service.dart';
import '../services/team_names.dart';
import '../widgets/pool_ball.dart';
import '../widgets/retro_icons.dart';
import '../widgets/xp_widgets.dart';
import 'active_game_screen.dart';

class GameSetupScreen extends StatefulWidget {
  final StorageService storage;
  final GameType gameType;

  const GameSetupScreen({
    super.key,
    required this.storage,
    required this.gameType,
  });

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final List<String> _selectedPlayerIds = [];
  String? _breakerId;

  // 4-player team mode
  List<String> _teamA = [];
  List<String> _teamB = [];
  String _teamAName = '';
  String _teamBName = '';
  bool _teamsAssigned = false;

  int get _requiredPlayers {
    switch (widget.gameType) {
      case GameType.twoPlayer:
        return 2;
      case GameType.threePlayer:
        return 3;
      case GameType.fourPlayer:
        return 4;
    }
  }

  String get _modeTitle {
    switch (widget.gameType) {
      case GameType.twoPlayer:
        return '2-Player Setup';
      case GameType.threePlayer:
        return '3-Player Cutthroat Setup';
      case GameType.fourPlayer:
        return '4-Player Teams Setup';
    }
  }

  String get _addressPath {
    switch (widget.gameType) {
      case GameType.twoPlayer:
        return 'C:\\Pool Hall\\Games\\1v1\\Setup\\';
      case GameType.threePlayer:
        return 'C:\\Pool Hall\\Games\\Cutthroat\\Setup\\';
      case GameType.fourPlayer:
        return 'C:\\Pool Hall\\Games\\Teams\\Setup\\';
    }
  }

  void _togglePlayer(String id) {
    setState(() {
      if (_selectedPlayerIds.contains(id)) {
        _selectedPlayerIds.remove(id);
        if (_breakerId == id) _breakerId = null;
        _teamsAssigned = false;
      } else if (_selectedPlayerIds.length < _requiredPlayers) {
        _selectedPlayerIds.add(id);
      }
    });
  }

  void _randomBreaker() {
    if (_selectedPlayerIds.isEmpty) return;
    setState(() {
      _breakerId =
          _selectedPlayerIds[Random().nextInt(_selectedPlayerIds.length)];
    });
  }

  void _assignRandomTeams() {
    if (_selectedPlayerIds.length != 4) return;
    final shuffled = List<String>.from(_selectedPlayerIds)..shuffle();
    final names = TeamNameGenerator.generatePair();
    setState(() {
      _teamA = [shuffled[0], shuffled[1]];
      _teamB = [shuffled[2], shuffled[3]];
      _teamAName = names.$1;
      _teamBName = names.$2;
      _teamsAssigned = true;
    });
  }

  void _swapPlayer(String playerId) {
    if (!_teamsAssigned) return;
    setState(() {
      if (_teamA.contains(playerId)) {
        final otherFromB = _teamB.first;
        _teamB.remove(otherFromB);
        _teamA.remove(playerId);
        _teamA.add(otherFromB);
        _teamB.add(playerId);
      } else {
        final otherFromA = _teamA.first;
        _teamA.remove(otherFromA);
        _teamB.remove(playerId);
        _teamB.add(otherFromA);
        _teamA.add(playerId);
      }
    });
  }

  void _reshuffleNames() {
    final names = TeamNameGenerator.generatePair();
    setState(() {
      _teamAName = names.$1;
      _teamBName = names.$2;
    });
  }

  void _startGame() {
    if (_selectedPlayerIds.length != _requiredPlayers) {
      showXpDialog(
        context: context,
        title: 'Error',
        message: 'Please select $_requiredPlayers players.',
        icon: Icons.error,
      );
      return;
    }

    if (_breakerId == null) {
      _randomBreaker();
    }

    if (widget.gameType == GameType.fourPlayer && !_teamsAssigned) {
      _assignRandomTeams();
      return;
    }

    // Build ball assignments for 3-player
    Map<String, List<int>>? ballAssignments;
    if (widget.gameType == GameType.threePlayer) {
      ballAssignments = {
        _selectedPlayerIds[0]: [1, 2, 3, 4, 5],
        _selectedPlayerIds[1]: [6, 7, 8, 9, 10],
        _selectedPlayerIds[2]: [11, 12, 13, 14, 15],
      };
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ActiveGameScreen(
          storage: widget.storage,
          gameType: widget.gameType,
          playerIds: _selectedPlayerIds,
          breakerId: _breakerId!,
          teamA: widget.gameType == GameType.fourPlayer ? _teamA : null,
          teamB: widget.gameType == GameType.fourPlayer ? _teamB : null,
          teamAName: widget.gameType == GameType.fourPlayer ? _teamAName : null,
          teamBName: widget.gameType == GameType.fourPlayer ? _teamBName : null,
          ballAssignments: ballAssignments,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final players = widget.storage.players;

    return Scaffold(
      backgroundColor: RetroTheme.darkBg,
      body: Column(
        children: [
          // Title bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A246A), Color(0xFF3A6EA5), Color(0xFF0A246A)],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.settings, size: 18, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  _modeTitle,
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
                    child: const Center(
                      child: Text('X',
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black, height: 1)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Toolbar
          Container(
            width: double.infinity,
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Row(
              children: [
                XpButton(
                  label: 'Random Break',
                  icon: Icons.casino,
                  compact: true,
                  onTap: _randomBreaker,
                ),
                if (widget.gameType == GameType.fourPlayer) ...[
                  const SizedBox(width: 8),
                  XpButton(
                    label: 'Random Teams',
                    icon: Icons.shuffle,
                    compact: true,
                    onTap: () {
                      if (_selectedPlayerIds.length == 4) {
                        _assignRandomTeams();
                      }
                    },
                  ),
                  if (_teamsAssigned) ...[
                    const SizedBox(width: 8),
                    XpButton(
                      label: 'New Names',
                      icon: Icons.refresh,
                      compact: true,
                      onTap: _reshuffleNames,
                    ),
                  ],
                ],
                const Spacer(),
                // Address bar
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: RetroTheme.sunkenBox(color: Colors.white),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    child: Row(
                      children: [
                        const Icon(Icons.folder_open, size: 14, color: Color(0xFFDAA520)),
                        const SizedBox(width: 6),
                        Text(
                          _addressPath,
                          style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.grey.shade800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Container(
              color: const Color(0xFFECE9D8),
              child: Row(
                children: [
                  // Left: player picker
                  Expanded(
                    flex: 3,
                    child: _buildPlayerPicker(players),
                  ),

                  // Right: setup preview
                  Expanded(
                    flex: 4,
                    child: _buildSetupPreview(),
                  ),
                ],
              ),
            ),
          ),

          // Bottom bar
          Container(
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${_selectedPlayerIds.length}/$_requiredPlayers players selected',
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.black54),
                ),
                const Spacer(),
                XpButton(
                  label: 'Start Game',
                  icon: Icons.play_arrow,
                  onTap: _startGame,
                ),
                const SizedBox(width: 8),
                XpButton(
                  label: 'Back',
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerPicker(List<Player> players) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.people, size: 14, color: Color(0xFF0A246A)),
              const SizedBox(width: 6),
              Text(
                'Select $_requiredPlayers Players',
                style: const TextStyle(
                  fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        // Player list
        Expanded(
          child: Container(
            color: Colors.white,
            child: ListView.builder(
              itemCount: players.length,
              itemBuilder: (context, index) {
                final player = players[index];
                final selected = _selectedPlayerIds.contains(player.id);
                final isBreaker = _breakerId == player.id;
                final canSelect = selected || _selectedPlayerIds.length < _requiredPlayers;

                return GestureDetector(
                  onTap: canSelect ? () => _togglePlayer(player.id) : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: selected ? const Color(0xFF316AC5).withAlpha(40) : (index.isEven ? Colors.white : const Color(0xFFF5F5F5)),
                    child: Row(
                      children: [
                        // Checkbox style
                        Container(
                          width: 16,
                          height: 16,
                          decoration: RetroTheme.sunkenBox(color: Colors.white),
                          child: selected
                              ? const Icon(Icons.check, size: 12, color: Color(0xFF0A246A))
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFFECE9D8),
                            border: Border.all(color: const Color(0xFFA0A0A0)),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Icon(
                            RetroIcons.fromCodePoint(player.iconCodePoint),
                            size: 18,
                            color: const Color(0xFF0A246A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                player.name,
                                style: TextStyle(
                                  fontFamily: 'Courier',
                                  fontSize: 12,
                                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                  color: canSelect ? Colors.black87 : Colors.grey,
                                ),
                              ),
                              Text(
                                '${widget.storage.winsForPlayer(player.id)}W - ${widget.storage.lossesForPlayer(player.id)}L',
                                style: const TextStyle(fontFamily: 'Courier', fontSize: 9, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        if (isBreaker)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700),
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(color: const Color(0xFFDAA520)),
                            ),
                            child: const Text(
                              'BREAK',
                              style: TextStyle(fontFamily: 'Courier', fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                          ),
                        if (selected && !isBreaker)
                          GestureDetector(
                            onTap: () => setState(() => _breakerId = player.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECE9D8),
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(color: const Color(0xFFA0A0A0)),
                              ),
                              child: const Text(
                                'Set Break',
                                style: TextStyle(fontFamily: 'Courier', fontSize: 8, color: Colors.black54),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetupPreview() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Preview title
          const Row(
            children: [
              Icon(Icons.preview, size: 14, color: Color(0xFF0A246A)),
              SizedBox(width: 6),
              Text(
                'Game Preview',
                style: TextStyle(
                  fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A246A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: Colors.grey.shade400),
          const SizedBox(height: 12),

          // Selected players with their details
          if (_selectedPlayerIds.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app, size: 40, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    Text(
                      'Select players from the list',
                      style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Breaker announcement
                    if (_breakerId != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: RetroTheme.sunkenBox(color: const Color(0xFFFFFFF0)),
                        child: Row(
                          children: [
                            const PoolBall(number: 1, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'BREAKING:',
                                    style: TextStyle(fontFamily: 'Courier', fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFDAA520)),
                                  ),
                                  Text(
                                    widget.storage.getPlayer(_breakerId!)?.name ?? '?',
                                    style: const TextStyle(fontFamily: 'Courier', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0A246A)),
                                  ),
                                ],
                              ),
                            ),
                            XpButton(
                              label: 'Reroll',
                              icon: Icons.casino,
                              compact: true,
                              onTap: _randomBreaker,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 3-player ball assignment preview
                    if (widget.gameType == GameType.threePlayer &&
                        _selectedPlayerIds.length == 3) ...[
                      _buildBallAssignment(),
                      const SizedBox(height: 16),
                    ],

                    // 4-player team preview
                    if (widget.gameType == GameType.fourPlayer && _teamsAssigned) ...[
                      _buildTeamPreview(),
                      const SizedBox(height: 16),
                    ],

                    // Player cards
                    if (widget.gameType == GameType.twoPlayer ||
                        (widget.gameType != GameType.fourPlayer || !_teamsAssigned))
                      ..._selectedPlayerIds.map((id) => _buildPlayerCard(id)),

                    // 2-player head-to-head preview
                    if (widget.gameType == GameType.twoPlayer &&
                        _selectedPlayerIds.length == 2) ...[
                      const SizedBox(height: 12),
                      _buildH2HPreview(),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(String playerId) {
    final player = widget.storage.getPlayer(playerId);
    if (player == null) return const SizedBox();
    final wins = widget.storage.winsForPlayer(playerId);
    final losses = widget.storage.lossesForPlayer(playerId);
    final total = wins + losses;
    final rate = total > 0 ? (wins / total * 100).toStringAsFixed(0) : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFECE9D8),
              border: Border.all(color: const Color(0xFF808080)),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Icon(RetroIcons.fromCodePoint(player.iconCodePoint), size: 24, color: const Color(0xFF0A246A)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                Text(
                  '$wins W - $losses L  ($rate%)',
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 10, color: Colors.black54),
                ),
              ],
            ),
          ),
          if (_breakerId == playerId)
            const PoolBall(number: 1, size: 22),
        ],
      ),
    );
  }

  Widget _buildBallAssignment() {
    final groups = [
      (_selectedPlayerIds[0], [1, 2, 3, 4, 5], 'Balls 1-5'),
      (_selectedPlayerIds[1], [6, 7, 8, 9, 10], 'Balls 6-10'),
      (_selectedPlayerIds[2], [11, 12, 13, 14, 15], 'Balls 11-15'),
    ];

    return Container(
      decoration: RetroTheme.sunkenBox(color: Colors.white),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.grid_view, size: 14, color: Color(0xFF0A246A)),
              SizedBox(width: 6),
              Text(
                'Ball Assignment',
                style: TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0A246A)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...groups.map((g) {
            final player = widget.storage.getPlayer(g.$1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      player?.name ?? '?',
                      style: const TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...g.$2.map((ball) => Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: PoolBall(number: ball, size: 26),
                      )),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTeamPreview() {
    return Column(
      children: [
        _buildTeamCard(_teamAName, _teamA, const Color(0xFF0A246A)),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'VS',
            style: TextStyle(fontFamily: 'Courier', fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF808080)),
          ),
        ),
        const SizedBox(height: 8),
        _buildTeamCard(_teamBName, _teamB, const Color(0xFF8B0000)),
      ],
    );
  }

  Widget _buildTeamCard(String teamName, List<String> memberIds, Color accentColor) {
    return Container(
      decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  teamName,
                  style: TextStyle(fontFamily: 'Courier', fontSize: 14, fontWeight: FontWeight.bold, color: accentColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...memberIds.map((id) {
            final player = widget.storage.getPlayer(id);
            if (player == null) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: GestureDetector(
                onTap: () => _swapPlayer(id),
                child: Row(
                  children: [
                    const SizedBox(width: 22),
                    Icon(RetroIcons.fromCodePoint(player.iconCodePoint), size: 16, color: const Color(0xFF0A246A)),
                    const SizedBox(width: 6),
                    Text(
                      player.name,
                      style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.black87),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Text(
                        'swap',
                        style: TextStyle(fontFamily: 'Courier', fontSize: 8, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildH2HPreview() {
    final p1Id = _selectedPlayerIds[0];
    final p2Id = _selectedPlayerIds[1];
    final p1 = widget.storage.getPlayer(p1Id);
    final p2 = widget.storage.getPlayer(p2Id);
    final p1Wins = widget.storage.winsAgainst(p1Id, p2Id);
    final p2Wins = widget.storage.winsAgainst(p2Id, p1Id);

    return Container(
      decoration: RetroTheme.sunkenBox(color: const Color(0xFFFFFFF0)),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.compare_arrows, size: 14, color: Color(0xFF0A246A)),
              SizedBox(width: 6),
              Text(
                'Head-to-Head History',
                style: TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0A246A)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${p1?.name ?? '?'}: $p1Wins wins',
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Color(0xFF008000)),
                ),
              ),
              Expanded(
                child: Text(
                  '${p2?.name ?? '?'}: $p2Wins wins',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Color(0xFFCC0000)),
                ),
              ),
            ],
          ),
          if (p1Wins + p2Wins > 0) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    if (p1Wins > 0)
                      Expanded(flex: p1Wins, child: Container(color: const Color(0xFF008000))),
                    if (p2Wins > 0)
                      Expanded(flex: p2Wins, child: Container(color: const Color(0xFFCC0000))),
                  ],
                ),
              ),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'First matchup! No history yet.',
                style: TextStyle(fontFamily: 'Courier', fontSize: 10, color: Colors.black54),
              ),
            ),
        ],
      ),
    );
  }
}
