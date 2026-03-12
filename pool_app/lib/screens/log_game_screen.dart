import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../models/game_record.dart';
import '../services/storage_service.dart';
import '../widgets/retro_icons.dart';
import '../widgets/xp_widgets.dart';

class LogGameScreen extends StatefulWidget {
  final StorageService storage;
  const LogGameScreen({super.key, required this.storage});

  @override
  State<LogGameScreen> createState() => _LogGameScreenState();
}

class _LogGameScreenState extends State<LogGameScreen> {
  String? _winnerId;
  String? _loserId;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _logGame() async {
    if (_winnerId == null || _loserId == null) {
      await showXpDialog(
        context: context,
        title: 'Error',
        message: 'Please select both a winner and a loser.',
        icon: Icons.error,
      );
      return;
    }
    if (_winnerId == _loserId) {
      await showXpDialog(
        context: context,
        title: 'Error',
        message: 'Winner and loser cannot be the same player!',
        icon: Icons.error,
      );
      return;
    }

    final game = GameRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      winnerId: _winnerId!,
      loserId: _loserId!,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    await widget.storage.logGame(game);

    if (!mounted) return;

    final winner = widget.storage.getPlayer(_winnerId!);
    final loser = widget.storage.getPlayer(_loserId!);

    await showXpDialog(
      context: context,
      title: 'Game Logged!',
      message:
          '${winner?.name ?? '?'} defeated ${loser?.name ?? '?'}!\n\nGame has been saved to the log.',
      icon: Icons.emoji_events,
    );

    if (mounted) Navigator.pop(context);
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
                  'Log New Game',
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
                            height: 1,
                          )),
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
              child: players.length < 2
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.people_outline,
                              size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          const Text(
                            'Not enough players!',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'You need at least 2 players to log a game.',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 16),
                          XpButton(
                            label: 'Go Back',
                            icon: Icons.arrow_back,
                            onTap: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          const Row(
                            children: [
                              Icon(Icons.sports_esports,
                                  size: 20, color: Color(0xFF0A246A)),
                              SizedBox(width: 8),
                              Text(
                                'Record Game Result',
                                style: TextStyle(
                                  fontFamily: 'Courier',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0A246A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Container(
                              height: 1, color: Colors.grey.shade400),
                          const SizedBox(height: 20),

                          // Winner selection
                          const Text(
                            'WINNER:',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF008000),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration:
                                RetroTheme.sunkenBox(color: Colors.white),
                            child: Column(
                              children: players.map((player) {
                                final selected = _winnerId == player.id;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _winnerId = player.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    color: selected
                                        ? const Color(0xFF316AC5)
                                        : null,
                                    child: Row(
                                      children: [
                                        Icon(
                                          RetroIcons.fromCodePoint(
                                              player.iconCodePoint),
                                          size: 20,
                                          color: selected
                                              ? Colors.white
                                              : const Color(0xFF0A246A),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          player.name,
                                          style: TextStyle(
                                            fontFamily: 'Courier',
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: selected
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        const Spacer(),
                                        if (selected)
                                          const Icon(Icons.emoji_events,
                                              size: 16,
                                              color: Color(0xFFFFD700)),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Loser selection
                          const Text(
                            'LOSER:',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFCC0000),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration:
                                RetroTheme.sunkenBox(color: Colors.white),
                            child: Column(
                              children: players.map((player) {
                                final selected = _loserId == player.id;
                                return GestureDetector(
                                  onTap: () =>
                                      setState(() => _loserId = player.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    color: selected
                                        ? const Color(0xFF316AC5)
                                        : null,
                                    child: Row(
                                      children: [
                                        Icon(
                                          RetroIcons.fromCodePoint(
                                              player.iconCodePoint),
                                          size: 20,
                                          color: selected
                                              ? Colors.white
                                              : const Color(0xFF0A246A),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          player.name,
                                          style: TextStyle(
                                            fontFamily: 'Courier',
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: selected
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Notes
                          XpTextField(
                            controller: _notesController,
                            label: 'Notes (optional):',
                            hintText: 'e.g. "scratched on 8-ball"',
                          ),

                          const SizedBox(height: 20),

                          // Head-to-head preview
                          if (_winnerId != null && _loserId != null && _winnerId != _loserId) ...[
                            Container(
                              decoration: RetroTheme.sunkenBox(
                                  color: const Color(0xFFFFFFF0)),
                              padding: const EdgeInsets.all(12),
                              child: _H2HPreview(
                                storage: widget.storage,
                                player1Id: _winnerId!,
                                player2Id: _loserId!,
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ],
                      ),
                    ),
            ),
          ),

          // Bottom button bar
          Container(
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                XpButton(
                  label: 'Log Game',
                  icon: Icons.check,
                  onTap: _logGame,
                ),
                const SizedBox(width: 8),
                XpButton(
                  label: 'Cancel',
                  icon: Icons.close,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _H2HPreview extends StatelessWidget {
  final StorageService storage;
  final String player1Id;
  final String player2Id;

  const _H2HPreview({
    required this.storage,
    required this.player1Id,
    required this.player2Id,
  });

  @override
  Widget build(BuildContext context) {
    final p1 = storage.getPlayer(player1Id);
    final p2 = storage.getPlayer(player2Id);
    final p1Wins = storage.winsAgainst(player1Id, player2Id);
    final p2Wins = storage.winsAgainst(player2Id, player1Id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.compare_arrows, size: 14, color: Color(0xFF0A246A)),
            SizedBox(width: 4),
            Text(
              'Head-to-Head Preview',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A246A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                '${p1?.name ?? '?'}: $p1Wins wins',
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 11,
                  color: Color(0xFF008000),
                ),
              ),
            ),
            Expanded(
              child: Text(
                '${p2?.name ?? '?'}: $p2Wins wins',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 11,
                  color: Color(0xFFCC0000),
                ),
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
                    Expanded(
                      flex: p1Wins,
                      child: Container(color: const Color(0xFF008000)),
                    ),
                  if (p2Wins > 0)
                    Expanded(
                      flex: p2Wins,
                      child: Container(color: const Color(0xFFCC0000)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
