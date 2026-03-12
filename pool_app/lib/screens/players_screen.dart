import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../services/storage_service.dart';
import '../widgets/retro_icons.dart';
import '../widgets/xp_widgets.dart';
import 'create_player_screen.dart';
import 'player_detail_screen.dart';

class PlayersScreen extends StatefulWidget {
  final StorageService storage;
  const PlayersScreen({super.key, required this.storage});

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  @override
  void initState() {
    super.initState();
    widget.storage.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    widget.storage.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final players = widget.storage.players;

    return Scaffold(
      backgroundColor: RetroTheme.darkBg,
      body: Column(
        children: [
          // XP title bar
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
                const Icon(Icons.people, size: 18, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  'Player Manager',
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                _TitleBtn(label: '_', onTap: () {}),
                const SizedBox(width: 2),
                _TitleBtn(label: '[]', onTap: () {}),
                const SizedBox(width: 2),
                _TitleBtn(
                  label: 'X',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Toolbar
          Container(
            width: double.infinity,
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                XpButton(
                  label: 'New Player',
                  icon: Icons.person_add,
                  compact: true,
                  onTap: () => _navigateToCreate(),
                ),
                const SizedBox(width: 8),
                XpButton(
                  label: 'Export All',
                  icon: Icons.save_alt,
                  compact: true,
                  onTap: () => _export(),
                ),
                const SizedBox(width: 8),
                XpButton(
                  label: 'Import',
                  icon: Icons.file_open,
                  compact: true,
                  onTap: () => _import(),
                ),
                const Spacer(),
                // Address bar style
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration:
                        RetroTheme.sunkenBox(color: Colors.white),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.folder_open,
                            size: 14, color: Color(0xFFDAA520)),
                        const SizedBox(width: 6),
                        Text(
                          'C:\\Pool Hall\\Players\\',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 11,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Column headers
          Container(
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: const Row(
              children: [
                SizedBox(width: 40),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Name',
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Record',
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Win Rate',
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                SizedBox(width: 40),
              ],
            ),
          ),

          // Player list
          Expanded(
            child: Container(
              color: Colors.white,
              child: players.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.folder_open,
                              size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'This folder is empty.',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Click "New Player" to add a player.',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: players.length,
                      itemBuilder: (context, index) {
                        final player = players[index];
                        final wins =
                            widget.storage.winsForPlayer(player.id);
                        final losses =
                            widget.storage.lossesForPlayer(player.id);
                        final total =
                            widget.storage.totalGamesForPlayer(player.id);
                        final winRate = total > 0
                            ? (wins / total * 100).toStringAsFixed(0)
                            : '-';

                        return _PlayerRow(
                          icon: RetroIcons.fromCodePoint(
                              player.iconCodePoint),
                          name: player.name,
                          record: '$wins W - $losses L',
                          winRate: total > 0 ? '$winRate%' : 'No games',
                          isEven: index.isEven,
                          onTap: () => _navigateToDetail(player.id),
                          onDelete: () => _confirmDelete(player.id, player.name),
                        );
                      },
                    ),
            ),
          ),

          // Status bar
          Container(
            width: double.infinity,
            decoration: RetroTheme.sunkenBox(color: const Color(0xFFECE9D8)),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${players.length} player(s)',
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.computer, size: 12, color: Colors.black54),
                const SizedBox(width: 4),
                const Text(
                  'My Computer',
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

  void _navigateToCreate() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePlayerScreen(storage: widget.storage),
      ),
    );
  }

  void _navigateToDetail(String playerId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PlayerDetailScreen(storage: widget.storage, playerId: playerId),
      ),
    );
  }

  Future<void> _confirmDelete(String id, String name) async {
    final result = await showXpDialog(
      context: context,
      title: 'Confirm Delete',
      message:
          'Are you sure you want to send "$name" to the Recycle Bin?\n\nThis will also delete all their game records.',
      confirmLabel: 'Yes',
      cancelLabel: 'No',
      icon: Icons.warning_amber,
    );
    if (result == true) {
      await widget.storage.deletePlayer(id);
    }
  }

  Future<void> _export() async {
    await widget.storage.exportAndShare();
  }

  Future<void> _import() async {
    final success = await widget.storage.importFromFile();
    if (!mounted) return;
    await showXpDialog(
      context: context,
      title: success ? 'Import Complete' : 'Import Failed',
      message: success
          ? 'Player and game data has been imported successfully.'
          : 'Could not read the selected file. Make sure it is a valid Pool Hall export.',
      icon: success ? Icons.check_circle : Icons.error,
    );
  }
}

class _PlayerRow extends StatefulWidget {
  final IconData icon;
  final String name;
  final String record;
  final String winRate;
  final bool isEven;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PlayerRow({
    required this.icon,
    required this.name,
    required this.record,
    required this.winRate,
    required this.isEven,
    required this.onTap,
    required this.onDelete,
  });

  @override
  State<_PlayerRow> createState() => _PlayerRowState();
}

class _PlayerRowState extends State<_PlayerRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          color: _hovered
              ? const Color(0xFF316AC5).withAlpha(60)
              : widget.isEven
                  ? Colors.white
                  : const Color(0xFFF5F5F5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              // Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFECE9D8),
                  border: Border.all(color: const Color(0xFFA0A0A0)),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Icon(widget.icon, size: 20, color: const Color(0xFF0A246A)),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  widget.name,
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _hovered ? const Color(0xFF0A246A) : Colors.black87,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  widget.record,
                  style: const TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  widget.winRate,
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 12,
                    color: widget.winRate == 'No games'
                        ? Colors.grey
                        : Colors.black87,
                  ),
                ),
              ),
              GestureDetector(
                onTap: widget.onDelete,
                child: const Icon(Icons.delete_outline,
                    size: 16, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _TitleBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
