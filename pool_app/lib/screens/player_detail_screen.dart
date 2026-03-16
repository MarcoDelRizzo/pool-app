import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../services/storage_service.dart';
import '../widgets/retro_icons.dart';
import '../widgets/xp_widgets.dart';
import 'create_player_screen.dart';

class PlayerDetailScreen extends StatefulWidget {
  final StorageService storage;
  final String playerId;

  const PlayerDetailScreen({
    super.key,
    required this.storage,
    required this.playerId,
  });

  @override
  State<PlayerDetailScreen> createState() => _PlayerDetailScreenState();
}

class _PlayerDetailScreenState extends State<PlayerDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    widget.storage.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    widget.storage.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final player = widget.storage.getPlayer(widget.playerId);
    if (player == null) {
      return Scaffold(
        backgroundColor: RetroTheme.darkBg,
        body: const Center(
          child: Text('Player not found',
              style: TextStyle(fontFamily: 'Courier', color: Colors.white)),
        ),
      );
    }

    final wins = widget.storage.winsForPlayer(player.id);
    final losses = widget.storage.lossesForPlayer(player.id);
    final total = widget.storage.totalGamesForPlayer(player.id);
    final winRate =
        total > 0 ? (wins / total * 100).toStringAsFixed(1) : '0.0';
    final rank = widget.storage.getRankForPlayer(player.id);
    final mmr = player.mmr.round();
    final isPlaced = player.isPlaced;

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
                Icon(
                  RetroIcons.fromCodePoint(player.iconCodePoint),
                  size: 18,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  '${player.name} - Player Properties',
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
              child: Column(
                children: [
                  // Player header card
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4D0C8),
                            border: Border.all(color: const Color(0xFF808080)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            RetroIcons.fromCodePoint(player.iconCodePoint),
                            size: 40,
                            color: const Color(0xFF0A246A),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Name & quick stats
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                player.name,
                                style: const TextStyle(
                                  fontFamily: 'Courier',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0A246A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Member since ${_formatDate(player.createdAt)}',
                                style: const TextStyle(
                                  fontFamily: 'Courier',
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (isPlaced)
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFD700),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                      child: Text(
                                        'RANK #$rank',
                                        style: const TextStyle(fontFamily: 'Courier', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$mmr MMR',
                                      style: const TextStyle(fontFamily: 'Courier', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0A246A)),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  'Unranked (${player.rankedGamesPlayed}/3 placements)',
                                  style: const TextStyle(fontFamily: 'Courier', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF808080)),
                                ),
                            ],
                          ),
                        ),
                        // Quick stats boxes
                        _StatBox(label: 'WINS', value: '$wins', color: const Color(0xFF008000)),
                        const SizedBox(width: 8),
                        _StatBox(label: 'LOSSES', value: '$losses', color: const Color(0xFFCC0000)),
                        const SizedBox(width: 8),
                        _StatBox(label: 'WIN %', value: '$winRate%', color: const Color(0xFF0A246A)),
                        const SizedBox(width: 8),
                        _StatBox(label: 'MMR', value: '$mmr', color: const Color(0xFFDAA520)),
                        if (rank != null) ...[
                          const SizedBox(width: 8),
                          _StatBox(label: 'RANK', value: '#$rank', color: const Color(0xFFDAA520)),
                        ],
                      ],
                    ),
                  ),

                  // XP-style tab bar
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFA0A0A0)),
                      ),
                    ),
                    child: Row(
                      children: [
                        _XpTab(
                          label: 'Overview',
                          icon: Icons.bar_chart,
                          selected: _tabController.index == 0,
                          onTap: () => setState(() => _tabController.index = 0),
                        ),
                        _XpTab(
                          label: 'Head-to-Head',
                          icon: Icons.compare_arrows,
                          selected: _tabController.index == 1,
                          onTap: () => setState(() => _tabController.index = 1),
                        ),
                        _XpTab(
                          label: 'Game Log',
                          icon: Icons.list_alt,
                          selected: _tabController.index == 2,
                          onTap: () => setState(() => _tabController.index = 2),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: XpButton(
                            label: 'Edit',
                            icon: Icons.edit,
                            compact: true,
                            onTap: () => _editPlayer(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tab content
                  Expanded(
                    child: IndexedStack(
                      index: _tabController.index,
                      children: [
                        _OverviewTab(
                          storage: widget.storage,
                          playerId: widget.playerId,
                          wins: wins,
                          losses: losses,
                          total: total,
                        ),
                        _HeadToHeadTab(
                          storage: widget.storage,
                          playerId: widget.playerId,
                        ),
                        _GameLogTab(
                          storage: widget.storage,
                          playerId: widget.playerId,
                        ),
                      ],
                    ),
                  ),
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
                  '$total game(s) played',
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.person, size: 12, color: Colors.black54),
                const SizedBox(width: 4),
                Text(
                  player.name,
                  style: const TextStyle(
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

  void _editPlayer() {
    final player = widget.storage.getPlayer(widget.playerId);
    if (player == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePlayerScreen(
          storage: widget.storage,
          editPlayer: player,
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

// --- Stat box widget ---

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      decoration: RetroTheme.sunkenBox(color: Colors.white),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Courier',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Courier',
              fontSize: 9,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

// --- XP Tab button ---

class _XpTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _XpTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECE9D8) : const Color(0xFFD4D0C8),
          border: Border(
            top: BorderSide(
              color: selected ? const Color(0xFFFFFFFF) : const Color(0xFFA0A0A0),
              width: selected ? 2 : 1,
            ),
            left: BorderSide(
              color: selected ? const Color(0xFFFFFFFF) : const Color(0xFFA0A0A0),
            ),
            right: const BorderSide(color: Color(0xFF808080)),
            bottom: BorderSide(
              color: selected ? const Color(0xFFECE9D8) : const Color(0xFFA0A0A0),
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF0A246A)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Overview Tab ---

class _OverviewTab extends StatelessWidget {
  final StorageService storage;
  final String playerId;
  final int wins;
  final int losses;
  final int total;

  const _OverviewTab({
    required this.storage,
    required this.playerId,
    required this.wins,
    required this.losses,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final recentGames = storage.gamesForPlayer(playerId).take(5).toList();

    // Win streak calculation
    int currentStreak = 0;
    bool? streakIsWins;
    for (final game in storage.gamesForPlayer(playerId)) {
      final isWin = game.playerWon(playerId);
      if (streakIsWins == null) {
        streakIsWins = isWin;
        currentStreak = 1;
      } else if (isWin == streakIsWins) {
        currentStreak++;
      } else {
        break;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Win/loss bar
          if (total > 0) ...[
            const Text(
              'Win/Loss Ratio',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: RetroTheme.sunkenBox(color: Colors.white),
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 24,
                      child: Row(
                        children: [
                          Expanded(
                            flex: wins,
                            child: Container(
                              color: const Color(0xFF008000),
                              alignment: Alignment.center,
                              child: wins > 0
                                  ? Text(
                                      '$wins W',
                                      style: const TextStyle(
                                        fontFamily: 'Courier',
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          if (losses > 0)
                            Expanded(
                              flex: losses,
                              child: Container(
                                color: const Color(0xFFCC0000),
                                alignment: Alignment.center,
                                child: Text(
                                  '$losses L',
                                  style: const TextStyle(
                                    fontFamily: 'Courier',
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total: $total games',
                        style: const TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                      if (streakIsWins != null)
                        Text(
                          'Current streak: $currentStreak ${streakIsWins ? 'W' : 'L'}',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: streakIsWins
                                ? const Color(0xFF008000)
                                : const Color(0xFFCC0000),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Recent games
          const Text(
            'Recent Games',
            style: TextStyle(
              fontFamily: 'Courier',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: RetroTheme.sunkenBox(color: Colors.white),
            child: recentGames.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No games played yet.',
                        style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: recentGames.map((game) {
                      final isWin = game.playerWon(playerId);
                      final opponents = isWin ? game.loserIds : game.winnerIds;
                      final opponentId = opponents.first;
                      final opponent = storage.getPlayer(opponentId);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom:
                                BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: isWin
                                    ? const Color(0xFF008000)
                                    : const Color(0xFFCC0000),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Center(
                                child: Text(
                                  isWin ? 'W' : 'L',
                                  style: const TextStyle(
                                    fontFamily: 'Courier',
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'vs ${opponent?.name ?? 'Unknown'}',
                              style: const TextStyle(
                                fontFamily: 'Courier',
                                fontSize: 11,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _formatDateTime(game.playedAt),
                              style: const TextStyle(
                                fontFamily: 'Courier',
                                fontSize: 10,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.month}/${dt.day}/${dt.year} ${hour}:${dt.minute.toString().padLeft(2, '0')} $period';
  }
}

// --- Head-to-Head Tab ---

class _HeadToHeadTab extends StatelessWidget {
  final StorageService storage;
  final String playerId;

  const _HeadToHeadTab({
    required this.storage,
    required this.playerId,
  });

  @override
  Widget build(BuildContext context) {
    final h2hMap = storage.headToHeadMap(playerId);

    if (h2hMap.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.compare_arrows, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No head-to-head data yet.',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Play some games to see matchup stats!',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    final entries = h2hMap.entries.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column headers
          Container(
            decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text('Opponent',
                      style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                ),
                Expanded(
                  flex: 1,
                  child: Text('W',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF008000))),
                ),
                Expanded(
                  flex: 1,
                  child: Text('L',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFCC0000))),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Win %',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                ),
                Expanded(
                  flex: 3,
                  child: Text('Record',
                      style: TextStyle(
                          fontFamily: 'Courier',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                ),
              ],
            ),
          ),

          // Rows
          Container(
            decoration: RetroTheme.sunkenBox(color: Colors.white),
            child: Column(
              children: entries.asMap().entries.map((entry) {
                final idx = entry.key;
                final opponentId = entry.value.key;
                final record = entry.value.value;
                final opponent = storage.getPlayer(opponentId);
                final h2hTotal = record.wins + record.losses;
                final h2hRate = h2hTotal > 0
                    ? (record.wins / h2hTotal * 100).toStringAsFixed(0)
                    : '0';

                return Container(
                  color: idx.isEven ? Colors.white : const Color(0xFFF5F5F5),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            if (opponent != null)
                              Icon(
                                RetroIcons.fromCodePoint(
                                    opponent.iconCodePoint),
                                size: 16,
                                color: const Color(0xFF0A246A),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              opponent?.name ?? 'Unknown',
                              style: const TextStyle(
                                fontFamily: 'Courier',
                                fontSize: 11,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${record.wins}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF008000),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${record.losses}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFCC0000),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '$h2hRate%',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      // Mini bar chart
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 14,
                          child: Row(
                            children: [
                              if (record.wins > 0)
                                Expanded(
                                  flex: record.wins,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF008000),
                                      borderRadius: BorderRadius.horizontal(
                                          left: const Radius.circular(2),
                                          right: record.losses == 0
                                              ? const Radius.circular(2)
                                              : Radius.zero),
                                    ),
                                  ),
                                ),
                              if (record.losses > 0)
                                Expanded(
                                  flex: record.losses,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFCC0000),
                                      borderRadius: BorderRadius.horizontal(
                                          left: record.wins == 0
                                              ? const Radius.circular(2)
                                              : Radius.zero,
                                          right: const Radius.circular(2)),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Game Log Tab ---

class _GameLogTab extends StatelessWidget {
  final StorageService storage;
  final String playerId;

  const _GameLogTab({
    required this.storage,
    required this.playerId,
  });

  @override
  Widget build(BuildContext context) {
    final games = storage.gamesForPlayer(playerId);

    if (games.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list_alt, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No games in the log.',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: games.length,
      itemBuilder: (context, index) {
        final game = games[index];
        final isWin = game.playerWon(playerId);
        final opponents = isWin ? game.loserIds : game.winnerIds;
                      final opponentId = opponents.first;
        final opponent = storage.getPlayer(opponentId);

        return Container(
          margin: const EdgeInsets.only(bottom: 2),
          color: index.isEven ? Colors.white : const Color(0xFFF5F5F5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              // Game number
              SizedBox(
                width: 32,
                child: Text(
                  '#${games.length - index}',
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ),
              // W/L badge
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isWin
                      ? const Color(0xFF008000)
                      : const Color(0xFFCC0000),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Center(
                  child: Text(
                    isWin ? 'W' : 'L',
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Opponent
              if (opponent != null) ...[
                Icon(
                  RetroIcons.fromCodePoint(opponent.iconCodePoint),
                  size: 14,
                  color: const Color(0xFF0A246A),
                ),
                const SizedBox(width: 4),
              ],
              Text(
                'vs ${opponent?.name ?? 'Unknown'}',
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 11,
                  color: Colors.black87,
                ),
              ),
              if (game.notes != null && game.notes!.isNotEmpty) ...[
                const SizedBox(width: 8),
                const Icon(Icons.note, size: 12, color: Colors.amber),
              ],
              const Spacer(),
              // Timestamp
              Text(
                _formatDateTime(game.playedAt),
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDateTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.month}/${dt.day} ${hour}:${dt.minute.toString().padLeft(2, '0')} $period';
  }
}
