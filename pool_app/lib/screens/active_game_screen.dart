import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../models/game_record.dart';
import '../models/player.dart';
import '../services/storage_service.dart';
import '../widgets/pool_ball.dart';
import '../widgets/retro_icons.dart';
import '../widgets/xp_widgets.dart';
import '../services/mmr_service.dart';

class ActiveGameScreen extends StatefulWidget {
  final StorageService storage;
  final GameType gameType;
  final List<String> playerIds;
  final String breakerId;
  final List<String>? teamA;
  final List<String>? teamB;
  final String? teamAName;
  final String? teamBName;
  final Map<String, List<int>>? ballAssignments;
  final bool isRanked;

  const ActiveGameScreen({
    super.key,
    required this.storage,
    required this.gameType,
    required this.playerIds,
    required this.breakerId,
    this.teamA,
    this.teamB,
    this.teamAName,
    this.teamBName,
    this.ballAssignments,
    this.isRanked = false,
  });

  @override
  State<ActiveGameScreen> createState() => _ActiveGameScreenState();
}

class _ActiveGameScreenState extends State<ActiveGameScreen> {
  late DateTime _startTime;
  late Timer _timer;
  Duration _elapsed = Duration.zero;
  late Stream<DateTime> _clockStream;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _elapsed = DateTime.now().difference(_startTime);
      });
    });
    _clockStream = Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _elapsedStr {
    final h = _elapsed.inHours;
    final m = _elapsed.inMinutes.remainder(60);
    final s = _elapsed.inSeconds.remainder(60);
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get _modeLabel {
    switch (widget.gameType) {
      case GameType.twoPlayer: return '1v1 Match';
      case GameType.threePlayer: return 'Cutthroat';
      case GameType.fourPlayer: return '2v2 Teams';
    }
  }

  Future<void> _endGame() async {
    final result = await showDialog<_GameOverResult>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _GameOverDialog(
        storage: widget.storage,
        gameType: widget.gameType,
        playerIds: widget.playerIds,
        teamA: widget.teamA,
        teamB: widget.teamB,
        teamAName: widget.teamAName,
        teamBName: widget.teamBName,
        elapsed: _elapsed,
      ),
    );
    if (result == null) return;

    final game = GameRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      gameType: widget.gameType,
      winnerIds: result.winnerIds,
      loserIds: result.loserIds,
      notes: result.notes,
      breakerId: widget.breakerId,
      teamAName: widget.teamAName,
      teamBName: widget.teamBName,
      ballAssignments: widget.ballAssignments,
      isRanked: widget.isRanked,
    );
    await widget.storage.logGame(game);
    if (!mounted) return;

    final winnerNames = result.winnerIds.map((id) => widget.storage.getPlayer(id)?.name ?? '?').join(' & ');
    final loserNames = result.loserIds.map((id) => widget.storage.getPlayer(id)?.name ?? '?').join(' & ');

    // Calculate and apply MMR changes for ranked games
    String mmrInfo = '';
    if (widget.isRanked) {
      final winners = result.winnerIds.map((id) => widget.storage.getPlayer(id)).whereType<Player>().toList();
      final losers = result.loserIds.map((id) => widget.storage.getPlayer(id)).whereType<Player>().toList();

      if (winners.isNotEmpty && losers.isNotEmpty) {
        final changes = MmrService.calculateMmrChanges(
          winners: winners,
          losers: losers,
          gameType: widget.gameType,
        );

        for (final change in changes) {
          await widget.storage.updatePlayerMmr(change.playerId, change.newMmr);
        }

        final mmrLines = <String>[];
        for (final change in changes) {
          final name = widget.storage.getPlayer(change.playerId)?.name ?? '?';
          final sign = change.delta >= 0 ? '+' : '';
          mmrLines.add('$name: $sign${change.delta.round()} MMR (${change.newMmr.round()})');
        }
        mmrInfo = '\n\n${mmrLines.join('\n')}';
      }
    }

    await showXpDialog(
      context: context,
      title: 'Game Logged!',
      message: '$winnerNames defeated $loserNames!\n\nRound time: $_elapsedStr$mmrInfo',
      icon: Icons.emoji_events,
    );
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _confirmQuit() async {
    final result = await showXpDialog(
      context: context,
      title: 'Quit Game?',
      message: 'Are you sure you want to quit?\nThis game will NOT be saved.',
      confirmLabel: 'Quit',
      cancelLabel: 'Keep Playing',
      icon: Icons.warning_amber,
    );
    if (result == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7E1CD),
      body: Column(
        children: [
          // XP title bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF0A246A), Color(0xFF3A6EA5), Color(0xFF0A246A)]),
              border: Border(bottom: BorderSide(color: Color(0xFF8B5A2B), width: 1)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const PoolBall(number: 8, size: 18),
                const SizedBox(width: 8),
                Text('Game In Progress - $_modeLabel',
                    style: const TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: widget.isRanked ? const Color(0xFFFFD700) : const Color(0xFF808080),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    widget.isRanked ? 'RANKED' : 'CASUAL',
                    style: TextStyle(
                      fontFamily: 'Courier', fontSize: 9, fontWeight: FontWeight.bold,
                      color: widget.isRanked ? Colors.black : Colors.white, letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                _BlinkingDot(),
                const SizedBox(width: 4),
                const Text('LIVE', style: TextStyle(fontFamily: 'Courier', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFFF4444))),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _confirmQuit,
                  child: Container(
                    width: 22, height: 22,
                    decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
                    child: const Center(child: Text('X', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black, height: 1))),
                  ),
                ),
              ],
            ),
          ),

          // Timer toolbar
          Container(
            width: double.infinity,
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Current time
                const Icon(Icons.access_time, size: 14, color: Color(0xFF808080)),
                const SizedBox(width: 6),
                StreamBuilder<DateTime>(
                  stream: _clockStream,
                  builder: (context, snapshot) {
                    final now = snapshot.data ?? DateTime.now();
                    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
                    final period = now.hour >= 12 ? 'PM' : 'AM';
                    return Text(
                      '${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $period',
                      style: const TextStyle(fontFamily: 'Courier', fontSize: 12, color: Color(0xFF808080)),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Container(width: 1, height: 20, color: const Color(0xFFA0A0A0)),
                const SizedBox(width: 16),
                // Round timer (prominent)
                const Icon(Icons.timer, size: 16, color: Color(0xFF0A246A)),
                const SizedBox(width: 6),
                const Text('ROUND: ', style: TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0A246A))),
                Text(_elapsedStr, style: const TextStyle(fontFamily: 'Courier', fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF008000))),
                const SizedBox(width: 16),
                Container(width: 1, height: 20, color: const Color(0xFFA0A0A0)),
                const SizedBox(width: 16),
                // Breaker
                const PoolBall(number: 1, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Break: ${widget.storage.getPlayer(widget.breakerId)?.name ?? '?'}',
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A246A)),
                ),
                const Spacer(),
                _GameOverButton(onTap: _endGame),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: Container(
              color: const Color(0xFFF6F1E1),
              padding: const EdgeInsets.all(16),
              child: _buildGameContent(),
            ),
          ),

          // Status bar
          Container(
            width: double.infinity,
            decoration: RetroTheme.sunkenBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 8, color: Color(0xFF008000)),
                const SizedBox(width: 6),
                Text('Game in progress  |  $_elapsedStr elapsed',
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.black87)),
                const Spacer(),
                Text(_modeLabel, style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent() {
    switch (widget.gameType) {
      case GameType.twoPlayer: return _build2PlayerContent();
      case GameType.threePlayer: return _build3PlayerContent();
      case GameType.fourPlayer: return _build4PlayerContent();
    }
  }

  Widget _build2PlayerContent() {
    final p1Id = widget.playerIds[0];
    final p2Id = widget.playerIds[1];
    return Row(
      children: [
        Expanded(child: _PlayerPanel(storage: widget.storage, playerId: p1Id, opponentId: p2Id)),
        // VS divider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const PoolBall(number: 8, size: 48),
              const SizedBox(height: 16),
              const Text('VS', style: TextStyle(fontFamily: 'Courier', fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF0A246A))),
              const SizedBox(height: 12),
              Container(width: 2, height: 60, color: const Color(0xFFD4D0C8)),
            ],
          ),
        ),
        Expanded(child: _PlayerPanel(storage: widget.storage, playerId: p2Id, opponentId: p1Id)),
      ],
    );
  }

  Widget _build3PlayerContent() {
    return Row(
      children: widget.playerIds.asMap().entries.map((entry) {
        final idx = entry.key;
        final playerId = entry.value;
        final balls = widget.ballAssignments?[playerId] ?? [];
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(left: idx > 0 ? 12 : 0),
            child: _ThreePlayerPanel(
              storage: widget.storage,
              playerId: playerId,
              balls: balls,
              allPlayerIds: widget.playerIds,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _build4PlayerContent() {
    return Row(
      children: [
        Expanded(
          child: _TeamPanel(storage: widget.storage, teamName: widget.teamAName ?? 'Team A', memberIds: widget.teamA ?? [], accentColor: const Color(0xFF0A246A)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const PoolBall(number: 8, size: 48),
              const SizedBox(height: 16),
              const Text('VS', style: TextStyle(fontFamily: 'Courier', fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF0A246A))),
            ],
          ),
        ),
        Expanded(
          child: _TeamPanel(storage: widget.storage, teamName: widget.teamBName ?? 'Team B', memberIds: widget.teamB ?? [], accentColor: const Color(0xFF8B0000)),
        ),
      ],
    );
  }
}

// --- Player stat panel (2-player, XP style) ---

class _PlayerPanel extends StatelessWidget {
  final StorageService storage;
  final String playerId;
  final String opponentId;

  const _PlayerPanel({required this.storage, required this.playerId, required this.opponentId});

  @override
  Widget build(BuildContext context) {
    final player = storage.getPlayer(playerId);
    if (player == null) return const SizedBox();

    final wins = storage.winsForPlayer(playerId);
    final losses = storage.lossesForPlayer(playerId);
    final total = wins + losses;
    final rate = total > 0 ? (wins / total * 100).toStringAsFixed(0) : '-';
    final h2hWins = storage.winsAgainst(playerId, opponentId);
    final h2hLosses = storage.lossesAgainst(playerId, opponentId);

    return Container(
      decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
      child: Column(
        children: [
          // Player header (like a group box title)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF4B7EB5), Color(0xFF3A6EA5)]),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(RetroIcons.fromCodePoint(player.iconCodePoint), size: 32, color: const Color(0xFF0A246A)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(player.name, style: const TextStyle(fontFamily: 'Courier', fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ],
            ),
          ),

          // Stats body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Overall record
                  _XpGroupBox(
                    title: 'Overall Record',
                    child: Row(
                      children: [
                        Expanded(child: _StatTile(value: '$wins', label: 'Wins', color: const Color(0xFF008000))),
                        Container(width: 1, height: 50, color: const Color(0xFFA0A0A0)),
                        Expanded(child: _StatTile(value: '$losses', label: 'Losses', color: const Color(0xFFCC0000))),
                        Container(width: 1, height: 50, color: const Color(0xFFA0A0A0)),
                        Expanded(child: _StatTile(value: '$rate%', label: 'Win Rate', color: const Color(0xFF0A246A))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Head to head
                  _XpGroupBox(
                    title: 'Head to Head',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _StatTile(value: '$h2hWins', label: 'Wins', color: const Color(0xFF008000))),
                            Container(width: 1, height: 50, color: const Color(0xFFA0A0A0)),
                            Expanded(child: _StatTile(value: '$h2hLosses', label: 'Losses', color: const Color(0xFFCC0000))),
                          ],
                        ),
                        if (h2hWins + h2hLosses > 0) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: SizedBox(
                              height: 10,
                              child: Row(
                                children: [
                                  if (h2hWins > 0) Expanded(flex: h2hWins, child: Container(color: const Color(0xFF008000))),
                                  if (h2hLosses > 0) Expanded(flex: h2hLosses, child: Container(color: const Color(0xFFCC0000))),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Recent form
                  _buildStreak(playerId),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreak(String playerId) {
    final recentGames = storage.gamesForPlayer(playerId).take(5).toList();
    if (recentGames.isEmpty) {
      return const Text('No games yet', style: TextStyle(fontFamily: 'Courier', fontSize: 12, color: Color(0xFF808080)));
    }
    return Column(
      children: [
        const Text('RECENT FORM', style: TextStyle(fontFamily: 'Courier', fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold, color: Color(0xFF808080))),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: recentGames.map((g) {
            final won = g.winnerIds.contains(playerId);
            return Container(
              width: 36, height: 36,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: won ? const Color(0xFF008000).withAlpha(25) : const Color(0xFFCC0000).withAlpha(25),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: won ? const Color(0xFF008000) : const Color(0xFFCC0000)),
              ),
              child: Center(
                child: Text(won ? 'W' : 'L',
                    style: TextStyle(fontFamily: 'Courier', fontSize: 16, fontWeight: FontWeight.bold, color: won ? const Color(0xFF008000) : const Color(0xFFCC0000))),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// --- XP-style group box ---

class _XpGroupBox extends StatelessWidget {
  final String title;
  final Widget child;

  const _XpGroupBox({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: RetroTheme.sunkenBox(color: Colors.white),
      child: Column(
        children: [
          // Title bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: const Color(0xFFECE9D8),
            child: Text(title, style: const TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0A246A))),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ],
      ),
    );
  }
}

// --- Stat tile ---

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatTile({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: TextStyle(fontFamily: 'Courier', fontSize: 44, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontFamily: 'Courier', fontSize: 14, fontWeight: FontWeight.bold, color: color.withAlpha(180))),
      ],
    );
  }
}

// --- 3-player panel ---

class _ThreePlayerPanel extends StatelessWidget {
  final StorageService storage;
  final String playerId;
  final List<int> balls;
  final List<String> allPlayerIds;

  const _ThreePlayerPanel({required this.storage, required this.playerId, required this.balls, required this.allPlayerIds});

  @override
  Widget build(BuildContext context) {
    final player = storage.getPlayer(playerId);
    if (player == null) return const SizedBox();

    final wins = storage.winsForPlayer(playerId);
    final losses = storage.lossesForPlayer(playerId);
    final total = wins + losses;
    final rate = total > 0 ? (wins / total * 100).toStringAsFixed(0) : '-';

    return Container(
      decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF4B7EB5), Color(0xFF3A6EA5)]),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                  child: Icon(RetroIcons.fromCodePoint(player.iconCodePoint), size: 22, color: const Color(0xFF0A246A)),
                ),
                const SizedBox(width: 10),
                Text(player.name, style: const TextStyle(fontFamily: 'Courier', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),

          // Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Ball assignment
                  Wrap(
                    spacing: 4, runSpacing: 4, alignment: WrapAlignment.center,
                    children: balls.map((b) => PoolBall(number: b, size: 28)).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Stats
                  _XpGroupBox(
                    title: 'Record',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('$wins', style: const TextStyle(fontFamily: 'Courier', fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFF008000))),
                        const Text(' W  ', style: TextStyle(fontFamily: 'Courier', fontSize: 14, color: Color(0xFF808080))),
                        Text('$losses', style: const TextStyle(fontFamily: 'Courier', fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFFCC0000))),
                        const Text(' L', style: TextStyle(fontFamily: 'Courier', fontSize: 14, color: Color(0xFF808080))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('$rate% Win Rate', style: const TextStyle(fontFamily: 'Courier', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0A246A))),

                  const Spacer(),

                  // Recent form
                  _buildMiniStreak(playerId),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStreak(String pid) {
    final recent = storage.gamesForPlayer(pid).take(3).toList();
    if (recent.isEmpty) return const SizedBox();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: recent.map((g) {
        final won = g.winnerIds.contains(pid);
        return Container(
          width: 28, height: 28,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: won ? const Color(0xFF008000).withAlpha(25) : const Color(0xFFCC0000).withAlpha(25),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: won ? const Color(0xFF008000) : const Color(0xFFCC0000)),
          ),
          child: Center(
            child: Text(won ? 'W' : 'L',
                style: TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold,
                    color: won ? const Color(0xFF008000) : const Color(0xFFCC0000))),
          ),
        );
      }).toList(),
    );
  }
}

// --- Team panel (4-player) ---

class _TeamPanel extends StatelessWidget {
  final StorageService storage;
  final String teamName;
  final List<String> memberIds;
  final Color accentColor;

  const _TeamPanel({required this.storage, required this.teamName, required this.memberIds, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
      child: Column(
        children: [
          // Team header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [accentColor, accentColor.withAlpha(200)]),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shield, size: 24, color: Colors.white),
                const SizedBox(width: 10),
                Text(teamName, style: const TextStyle(fontFamily: 'Courier', fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),

          // Members
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ...memberIds.map((id) {
                    final player = storage.getPlayer(id);
                    if (player == null) return const SizedBox();
                    final wins = storage.winsForPlayer(id);
                    final losses = storage.lossesForPlayer(id);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: RetroTheme.sunkenBox(color: Colors.white),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFFECE9D8),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Icon(RetroIcons.fromCodePoint(player.iconCodePoint), size: 22, color: const Color(0xFF0A246A)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(player.name, style: const TextStyle(fontFamily: 'Courier', fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Text('$wins', style: const TextStyle(fontFamily: 'Courier', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF008000))),
                                    const Text(' W  ', style: TextStyle(fontFamily: 'Courier', fontSize: 13, color: Color(0xFF808080))),
                                    Text('$losses', style: const TextStyle(fontFamily: 'Courier', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFCC0000))),
                                    const Text(' L', style: TextStyle(fontFamily: 'Courier', fontSize: 13, color: Color(0xFF808080))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const Spacer(),
                  _buildCombinedRate(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCombinedRate() {
    int totalWins = 0;
    int totalGames = 0;
    for (final id in memberIds) {
      totalWins += storage.winsForPlayer(id);
      totalGames += storage.totalGamesForPlayer(id);
    }
    final rate = totalGames > 0 ? (totalWins / totalGames * 100).toStringAsFixed(0) : '-';
    return Column(
      children: [
        const Text('COMBINED WIN RATE', style: TextStyle(fontFamily: 'Courier', fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold, color: Color(0xFF808080))),
        const SizedBox(height: 4),
        Text('$rate%', style: const TextStyle(fontFamily: 'Courier', fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFF0A246A))),
      ],
    );
  }
}

// --- Blinking dot ---

class _BlinkingDot extends StatefulWidget {
  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 8, height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(const Color(0xFFFF0000), const Color(0x44FF0000), _controller.value),
          ),
        );
      },
    );
  }
}

// --- Game Over button ---

class _GameOverButton extends StatefulWidget {
  final VoidCallback onTap;
  const _GameOverButton({required this.onTap});
  @override
  State<_GameOverButton> createState() => _GameOverButtonState();
}

class _GameOverButtonState extends State<_GameOverButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: Container(
        decoration: _pressed
            ? RetroTheme.sunkenBox(color: const Color(0xFF8B0000))
            : RetroTheme.raisedBox(color: const Color(0xFFCC0000)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stop_circle, size: 16, color: _pressed ? Colors.white70 : Colors.white),
            const SizedBox(width: 8),
            Text('GAME OVER',
                style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, fontSize: 12,
                    color: _pressed ? Colors.white70 : Colors.white, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

// --- Game Over dialog ---

class _GameOverResult {
  final List<String> winnerIds;
  final List<String> loserIds;
  final String? notes;
  _GameOverResult({required this.winnerIds, required this.loserIds, this.notes});
}

class _GameOverDialog extends StatefulWidget {
  final StorageService storage;
  final GameType gameType;
  final List<String> playerIds;
  final List<String>? teamA;
  final List<String>? teamB;
  final String? teamAName;
  final String? teamBName;
  final Duration elapsed;

  const _GameOverDialog({
    required this.storage, required this.gameType, required this.playerIds,
    required this.teamA, required this.teamB, this.teamAName, this.teamBName, required this.elapsed,
  });

  @override
  State<_GameOverDialog> createState() => _GameOverDialogState();
}

class _GameOverDialogState extends State<_GameOverDialog> {
  String? _selectedWinnerId;
  String? _selectedWinningTeam;
  final _notesController = TextEditingController();

  @override
  void dispose() { _notesController.dispose(); super.dispose(); }

  void _submit() {
    List<String> winnerIds;
    List<String> loserIds;
    if (widget.gameType == GameType.fourPlayer) {
      if (_selectedWinningTeam == null) { showXpDialog(context: context, title: 'Error', message: 'Select the winning team.', icon: Icons.error); return; }
      if (_selectedWinningTeam == 'A') { winnerIds = widget.teamA!; loserIds = widget.teamB!; } else { winnerIds = widget.teamB!; loserIds = widget.teamA!; }
    } else {
      if (_selectedWinnerId == null) { showXpDialog(context: context, title: 'Error', message: 'Select the winner.', icon: Icons.error); return; }
      winnerIds = [_selectedWinnerId!];
      loserIds = widget.playerIds.where((id) => id != _selectedWinnerId).toList();
    }
    Navigator.pop(context, _GameOverResult(winnerIds: winnerIds, loserIds: loserIds,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.elapsed.inMinutes.remainder(60);
    final s = widget.elapsed.inSeconds.remainder(60);
    final timeStr = '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    return Center(
      child: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 420,
          child: XpWindow(
            title: 'Game Over - Select Winner',
            onClose: () => Navigator.pop(context),
            child: Container(
              color: const Color(0xFFECE9D8),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.timer, size: 16, color: Color(0xFF0A246A)),
                    const SizedBox(width: 6),
                    Text('Round Time: $timeStr', style: const TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A246A))),
                  ]),
                  const SizedBox(height: 12),
                  Container(height: 1, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text('Who won?', style: TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 8),
                  if (widget.gameType == GameType.fourPlayer) ...[
                    _TeamOption(teamName: widget.teamAName ?? 'Team A', memberIds: widget.teamA!, storage: widget.storage,
                        selected: _selectedWinningTeam == 'A', onTap: () => setState(() => _selectedWinningTeam = 'A')),
                    const SizedBox(height: 8),
                    _TeamOption(teamName: widget.teamBName ?? 'Team B', memberIds: widget.teamB!, storage: widget.storage,
                        selected: _selectedWinningTeam == 'B', onTap: () => setState(() => _selectedWinningTeam = 'B')),
                  ] else ...[
                    Container(
                      decoration: RetroTheme.sunkenBox(color: Colors.white),
                      child: Column(
                        children: widget.playerIds.map((id) {
                          final player = widget.storage.getPlayer(id);
                          final selected = _selectedWinnerId == id;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedWinnerId = id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              color: selected ? const Color(0xFF316AC5) : null,
                              child: Row(children: [
                                if (player != null) Icon(RetroIcons.fromCodePoint(player.iconCodePoint), size: 20,
                                    color: selected ? Colors.white : const Color(0xFF0A246A)),
                                const SizedBox(width: 8),
                                Text(player?.name ?? '?', style: TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold,
                                    color: selected ? Colors.white : Colors.black87)),
                                const Spacer(),
                                if (selected) const Icon(Icons.emoji_events, size: 16, color: Color(0xFFFFD700)),
                              ]),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  XpTextField(controller: _notesController, label: 'Game Description (optional):', hintText: 'e.g. "comeback from 3 balls down"'),
                  const SizedBox(height: 16),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    XpButton(label: 'Save Game', icon: Icons.save, onTap: _submit),
                    const SizedBox(width: 8),
                    XpButton(label: 'Cancel', icon: Icons.close, onTap: () => Navigator.pop(context)),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TeamOption extends StatelessWidget {
  final String teamName;
  final List<String> memberIds;
  final StorageService storage;
  final bool selected;
  final VoidCallback onTap;

  const _TeamOption({required this.teamName, required this.memberIds, required this.storage, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: selected
            ? BoxDecoration(color: const Color(0xFF316AC5).withAlpha(30), border: Border.all(color: const Color(0xFF316AC5), width: 2), borderRadius: BorderRadius.circular(4))
            : RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          const Icon(Icons.shield, size: 20, color: Color(0xFF0A246A)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(teamName, style: const TextStyle(fontFamily: 'Courier', fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A246A))),
            Text(memberIds.map((id) => storage.getPlayer(id)?.name ?? '?').join(' & '),
                style: const TextStyle(fontFamily: 'Courier', fontSize: 10, color: Colors.black54)),
          ])),
          if (selected) const Icon(Icons.emoji_events, size: 20, color: Color(0xFFFFD700)),
        ]),
      ),
    );
  }
}
