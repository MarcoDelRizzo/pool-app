import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../main.dart' show storageService;
import '../widgets/xp_widgets.dart';
import '../widgets/pool_ball.dart';
import 'players_screen.dart';
import 'game_mode_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    storageService.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    storageService.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7E1CD),
      body: Column(
        children: [
          // XP title bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A246A), Color(0xFF3A6EA5), Color(0xFF0A246A)],
              ),
              border: Border(bottom: BorderSide(color: Color(0xFF8B5A2B), width: 1)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const PoolBall(number: 8, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Basement Pool Hall',
                  style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                ),
                const Spacer(),
                _WindowButton(label: '_', onTap: () {}),
                const SizedBox(width: 2),
                _WindowButton(label: '[]', onTap: () {}),
                const SizedBox(width: 2),
                _WindowButton(label: 'X', onTap: () {}),
              ],
            ),
          ),

          // Menu bar
          Container(
            width: double.infinity,
            decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                _MenuBarItem(label: 'File', onTap: () {}),
                _MenuBarItem(label: 'Games', onTap: () => _navigateToLogGame()),
                _MenuBarItem(label: 'Players', onTap: () => _navigateToPlayers()),
                _MenuBarItem(label: 'Stats', onTap: () {}),
                _MenuBarItem(label: 'Help', onTap: () => _showAbout()),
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
                _ToolbarButton(icon: Icons.arrow_back, tooltip: 'Back', onTap: () {}),
                _ToolbarButton(icon: Icons.arrow_forward, tooltip: 'Forward', onTap: () {}),
                const SizedBox(width: 4),
                Container(width: 1, height: 20, color: const Color(0xFFA0A0A0)),
                const SizedBox(width: 4),
                _ToolbarButton(icon: Icons.refresh, tooltip: 'Refresh', onTap: () => setState(() {})),
                _ToolbarButton(icon: Icons.home, tooltip: 'Home', onTap: () {}),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: RetroTheme.sunkenBox(color: Colors.white),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    child: Row(
                      children: [
                        const Icon(Icons.folder_open, size: 14, color: Color(0xFFDAA520)),
                        const SizedBox(width: 6),
                        Text(
                          'C:\\Pool Hall\\Dashboard\\',
                          style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.grey.shade800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: Row(
              children: [
                // Left sidebar - XP folder task pane style
                Container(
                  width: 220,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF7B9CC6), Color(0xFF6B8EB5), Color(0xFF5A7EA4)],
                    ),
                  ),
                  child: Column(
                    children: [
                      // Pool hall info panel
                      _TaskPaneSection(
                        title: 'Pool Hall Tasks',
                        icon: Icons.sports_esports,
                        children: [
                          _TaskPaneLink(icon: Icons.play_arrow, label: 'Casual Game', onTap: () => _navigateToGame(ranked: false)),
                          _TaskPaneLink(icon: Icons.emoji_events, label: 'Ranked Game', onTap: () => _navigateToGame(ranked: true)),
                          _TaskPaneLink(icon: Icons.person_add, label: 'Add Player', onTap: () => _navigateToPlayers()),
                          _TaskPaneLink(icon: Icons.save_alt, label: 'Export Data', onTap: () => storageService.exportAndShare()),
                          _TaskPaneLink(icon: Icons.file_open, label: 'Import Data', onTap: () => _import()),
                        ],
                      ),
                      _TaskPaneSection(
                        title: 'Table Status',
                        icon: Icons.info_outline,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 8, height: 8,
                                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF00CC00)),
                                ),
                                const SizedBox(width: 8),
                                const Text('Table Available', style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.white)),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: Text(
                              '${storageService.players.length} player(s) registered',
                              style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Color(0xFFD4E4F7)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: Text(
                              '${storageService.games.length} game(s) played',
                              style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Color(0xFFD4E4F7)),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Clock at the bottom of sidebar
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        child: _LiveClock(),
                      ),
                    ],
                  ),
                ),

                // Right: main content area (white, like XP file explorer)
                Expanded(
                  child: Container(
                    color: const Color(0xFFF6F1E1),
                    child: Column(
                      children: [
                        // Column headers
                        Container(
                          decoration: RetroTheme.raisedBox(color: const Color(0xFFECE9D8)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: const Row(
                            children: [
                              SizedBox(width: 56),
                              Expanded(flex: 3, child: Text('Name', style: TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87))),
                              Expanded(flex: 2, child: Text('Type', style: TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87))),
                              Expanded(flex: 2, child: Text('Description', style: TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87))),
                            ],
                          ),
                        ),

                        // File/folder items
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.all(8),
                            children: [
                              _ExplorerItem(
                                icon: Icons.sports_esports,
                                iconColor: const Color(0xFF808080),
                                name: 'Casual Game',
                                type: 'Shortcut',
                                description: 'Play for fun (W/L only)',
                                onTap: () => _navigateToGame(ranked: false),
                                onDoubleTap: () => _navigateToGame(ranked: false),
                              ),
                              _ExplorerItem(
                                icon: Icons.emoji_events,
                                iconColor: const Color(0xFFDAA520),
                                name: 'Ranked Game',
                                type: 'Shortcut',
                                description: 'Compete for MMR & rank',
                                onTap: () => _navigateToGame(ranked: true),
                                onDoubleTap: () => _navigateToGame(ranked: true),
                              ),
                              _ExplorerItem(
                                icon: Icons.people,
                                iconColor: const Color(0xFF0A246A),
                                name: 'Player Manager',
                                type: 'Application',
                                description: 'View and manage players',
                                onTap: () => _navigateToPlayers(),
                                onDoubleTap: () => _navigateToPlayers(),
                              ),
                              _ExplorerItem(
                                icon: Icons.military_tech,
                                iconColor: const Color(0xFFDAA520),
                                name: 'Tournament',
                                type: 'Shortcut',
                                description: 'Coming soon...',
                                onTap: () {},
                                onDoubleTap: () {},
                              ),
                              _ExplorerItem(
                                icon: Icons.bar_chart,
                                iconColor: const Color(0xFF008000),
                                name: 'Stats',
                                type: 'Application',
                                description: 'View game statistics',
                                onTap: () {},
                                onDoubleTap: () {},
                              ),
                              _ExplorerItem(
                                icon: Icons.save_alt,
                                iconColor: const Color(0xFF0A246A),
                                name: 'Export All Data',
                                type: 'Shortcut',
                                description: 'Save data to file',
                                onTap: () => storageService.exportAndShare(),
                                onDoubleTap: () => storageService.exportAndShare(),
                              ),
                              _ExplorerItem(
                                icon: Icons.file_open,
                                iconColor: const Color(0xFFDAA520),
                                name: 'Import Data',
                                type: 'Shortcut',
                                description: 'Load data from file',
                                onTap: () => _import(),
                                onDoubleTap: () => _import(),
                              ),

                              // Separator
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Divider(height: 1, color: Color(0xFFD4D0C8)),
                              ),

                              // Recent games section header
                              Padding(
                                padding: const EdgeInsets.only(left: 8, bottom: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.history, size: 14, color: Color(0xFF808080)),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Recent Games (${storageService.games.length})',
                                      style: const TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF808080)),
                                    ),
                                  ],
                                ),
                              ),

                              if (storageService.games.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.only(left: 64),
                                  child: Text(
                                    'No games played yet. Start a new game!',
                                    style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Color(0xFF808080)),
                                  ),
                                )
                              else
                                ...storageService.games.reversed.take(6).map((game) {
                                  final winners = game.winnerIds.map((id) => storageService.getPlayer(id)?.name ?? '?').join(' & ');
                                  final losers = game.loserIds.map((id) => storageService.getPlayer(id)?.name ?? '?').join(' & ');
                                  return _ExplorerItem(
                                    icon: Icons.description,
                                    iconColor: const Color(0xFF808080),
                                    name: '$winners vs $losers',
                                    type: game.gameType.name,
                                    description: game.notes ?? '$winners won',
                                    onTap: () {},
                                    onDoubleTap: () {},
                                  );
                                }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Status bar
          Container(
            width: double.infinity,
            decoration: RetroTheme.sunkenBox(color: const Color(0xFFECE9D8)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.check_circle, size: 12, color: Color(0xFF008000)),
                const SizedBox(width: 4),
                Text('${storageService.players.length} player(s)  |  ${storageService.games.length} game(s)',
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.black87)),
                const Spacer(),
                Container(width: 1, height: 14, color: const Color(0xFFA0A0A0)),
                const SizedBox(width: 8),
                const Icon(Icons.computer, size: 12, color: Colors.black54),
                const SizedBox(width: 4),
                const Text('Basement Pool Hall v1.0', style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToPlayers() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => PlayersScreen(storage: storageService)));
  }

  void _navigateToGame({required bool ranked}) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => GameModeScreen(storage: storageService, isRanked: ranked)));
  }

  void _navigateToLogGame() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => GameModeScreen(storage: storageService, isRanked: false)));
  }

  Future<void> _import() async {
    final success = await storageService.importFromFile();
    if (!mounted) return;
    await showXpDialog(
      context: context,
      title: success ? 'Import Complete' : 'Import Failed',
      message: success ? 'Data imported successfully!' : 'Could not read the file.',
      icon: success ? Icons.check_circle : Icons.error,
    );
  }

  void _showAbout() {
    showXpDialog(
      context: context,
      title: 'About Basement Pool Hall',
      message: 'Basement Pool Hall v1.0\n\nTrack your pool games, stats, and rivalries in your basement.\n\nBuilt with Flutter.',
      icon: Icons.info,
    );
  }
}

// --- XP Task Pane Section (blue sidebar panels) ---

class _TaskPaneSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _TaskPaneSection({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4B7EB5), Color(0xFF3A6EA5)],
            ),
            border: Border(bottom: BorderSide(color: Color(0xFF2A5E95), width: 1)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 14, color: Colors.white),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontFamily: 'Courier', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ),
        // Section content
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: const BoxDecoration(
            color: Color(0xFF6B8EB5),
            border: Border(bottom: BorderSide(color: Color(0xFF5A7EA4), width: 1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }
}

// --- Task pane clickable link ---

class _TaskPaneLink extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _TaskPaneLink({required this.icon, required this.label, required this.onTap});

  @override
  State<_TaskPaneLink> createState() => _TaskPaneLinkState();
}

class _TaskPaneLinkState extends State<_TaskPaneLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          color: _hovered ? const Color(0xFF5A7EA4) : Colors.transparent,
          child: Row(
            children: [
              Icon(widget.icon, size: 14, color: const Color(0xFFD4E4F7)),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 11,
                  color: Colors.white,
                  decoration: _hovered ? TextDecoration.underline : null,
                  decorationColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Explorer item (file/folder row) ---

class _ExplorerItem extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String name;
  final String type;
  final String description;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;

  const _ExplorerItem({
    required this.icon,
    required this.iconColor,
    required this.name,
    required this.type,
    required this.description,
    required this.onTap,
    required this.onDoubleTap,
  });

  @override
  State<_ExplorerItem> createState() => _ExplorerItemState();
}

class _ExplorerItemState extends State<_ExplorerItem> {
  bool _hovered = false;
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          setState(() => _selected = true);
          widget.onTap();
        },
        onDoubleTap: widget.onDoubleTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          color: _selected
              ? const Color(0xFF316AC5).withAlpha(40)
              : _hovered
                  ? const Color(0xFF316AC5).withAlpha(20)
                  : Colors.transparent,
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFECE9D8),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Icon(widget.icon, size: 24, color: widget.iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Text(
                  widget.name,
                  style: const TextStyle(fontFamily: 'Courier', fontSize: 12, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  widget.type,
                  style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.grey.shade600),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  widget.description,
                  style: TextStyle(fontFamily: 'Courier', fontSize: 11, color: Colors.grey.shade600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Window chrome ---

class _WindowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _WindowButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22, height: 22,
        decoration: RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)),
        child: Center(child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black, height: 1))),
      ),
    );
  }
}

class _MenuBarItem extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _MenuBarItem({required this.label, required this.onTap});

  @override
  State<_MenuBarItem> createState() => _MenuBarItemState();
}

class _MenuBarItemState extends State<_MenuBarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          color: _hovered ? const Color(0xFF316AC5).withAlpha(40) : Colors.transparent,
          child: Text(widget.label, style: const TextStyle(fontFamily: 'Courier', fontSize: 12, color: Colors.black87)),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _ToolbarButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  State<_ToolbarButton> createState() => _ToolbarButtonState();
}

class _ToolbarButtonState extends State<_ToolbarButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Tooltip(
          message: widget.tooltip,
          child: Container(
            width: 26, height: 26,
            decoration: _hovered ? RetroTheme.raisedBox(color: const Color(0xFFD4D0C8)) : null,
            child: Icon(widget.icon, size: 16, color: Colors.black54),
          ),
        ),
      ),
    );
  }
}

class _LiveClock extends StatefulWidget {
  @override
  State<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<_LiveClock> {
  late Stream<DateTime> _clockStream;

  @override
  void initState() {
    super.initState();
    _clockStream = Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DateTime>(
      stream: _clockStream,
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
        final period = now.hour >= 12 ? 'PM' : 'AM';
        final time = '${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} $period';
        return Text(time, style: const TextStyle(fontFamily: 'Courier', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFD4E4F7)));
      },
    );
  }
}
