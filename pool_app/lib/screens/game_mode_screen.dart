import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../services/storage_service.dart';
import '../widgets/pool_ball.dart';
import '../widgets/xp_widgets.dart';
import 'game_setup_screen.dart';
import '../models/game_record.dart';

class GameModeScreen extends StatelessWidget {
  final StorageService storage;
  const GameModeScreen({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetroTheme.darkBg,
      body: Column(
        children: [
          // Title bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0A246A),
                  Color(0xFF3A6EA5),
                  Color(0xFF0A246A),
                ],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.sports_esports, size: 18, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  'New Game - Select Mode',
                  style: TextStyle(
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
                    decoration:
                        RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
                    child: const Center(
                      child: Text('X',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              height: 1)),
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
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.videogame_asset,
                            size: 20, color: Color(0xFF0A246A)),
                        const SizedBox(width: 8),
                        const Text(
                          'Choose Your Game Mode',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0A246A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(height: 1, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Select how many players are racking up.',
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Game mode cards
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: _GameModeCard(
                              title: '2 Players',
                              subtitle: 'Classic 1v1',
                              description: 'Head-to-head match.\nPick your opponent\nand settle the score.',
                              balls: const [1, 8],
                              playerCount: 2,
                              onTap: () => _startSetup(context, GameType.twoPlayer),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _GameModeCard(
                              title: '3 Players',
                              subtitle: 'Cutthroat',
                              description: 'Three-way battle.\nBalls split 1-5, 6-10,\n11-15 per player.',
                              balls: const [1, 6, 11],
                              playerCount: 3,
                              onTap: () => _startSetup(context, GameType.threePlayer),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _GameModeCard(
                              title: '4 Players',
                              subtitle: 'Teams',
                              description: 'Pick teams or go random.\nGet a team name and\ncompete 2v2.',
                              balls: const [3, 5, 10, 12],
                              playerCount: 4,
                              onTap: () => _startSetup(context, GameType.fourPlayer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Status bar
          Container(
            width: double.infinity,
            decoration: RetroTheme.sunkenBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${storage.players.length} player(s) available',
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.sports_esports, size: 12, color: Colors.black54),
                const SizedBox(width: 4),
                const Text(
                  'Game Lobby',
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startSetup(BuildContext context, GameType type) {
    final minPlayers = type == GameType.twoPlayer
        ? 2
        : type == GameType.threePlayer
            ? 3
            : 4;
    if (storage.players.length < minPlayers) {
      showXpDialog(
        context: context,
        title: 'Not Enough Players',
        message:
            'You need at least $minPlayers players for this game mode.\n\nCurrent roster: ${storage.players.length} player(s).\n\nGo to Player Manager to add more.',
        icon: Icons.warning_amber,
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            GameSetupScreen(storage: storage, gameType: type),
      ),
    );
  }
}

class _GameModeCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String description;
  final List<int> balls;
  final int playerCount;
  final VoidCallback onTap;

  const _GameModeCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.balls,
    required this.playerCount,
    required this.onTap,
  });

  @override
  State<_GameModeCard> createState() => _GameModeCardState();
}

class _GameModeCardState extends State<_GameModeCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: _hovered
              ? BoxDecoration(
                  color: const Color(0xFFD4D0C8),
                  border: Border.all(color: const Color(0xFF316AC5), width: 2),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF316AC5).withAlpha(30),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                )
              : RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Ball display
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: widget.balls
                      .map((b) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: PoolBall(number: b, size: 32),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                // Player count icon row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.playerCount,
                    (_) => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(Icons.person, size: 18, color: Color(0xFF0A246A)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A246A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.subtitle,
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF808080),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 1,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 10,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                XpButton(
                  label: 'Select',
                  icon: Icons.arrow_forward,
                  onTap: widget.onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
