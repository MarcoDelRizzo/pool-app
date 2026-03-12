import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../main.dart' show storageService;
import '../widgets/xp_widgets.dart';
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
      backgroundColor: RetroTheme.darkBg,
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [
                  Color(0xFF0D1B2A),
                  Color(0xFF0A0A2E),
                  Color(0xFF050510),
                ],
              ),
            ),
          ),

          Column(
            children: [
              // XP-style title bar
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    // Pool ball mini icon
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment(-0.3, -0.3),
                          colors: [Colors.white, Colors.grey],
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '8',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Basement Pool Hall',
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    // Fake window buttons
                    _WindowButton(label: '_', onTap: () {}),
                    const SizedBox(width: 2),
                    _WindowButton(label: '[]', onTap: () {}),
                    const SizedBox(width: 2),
                    _WindowButton(label: 'X', onTap: () {}),
                  ],
                ),
              ),

              // XP-style menu bar
              Container(
                width: double.infinity,
                decoration: RetroTheme.raisedBox(
                  color: const Color(0xFFECE9D8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    _MenuBarItem(
                      label: 'File',
                      icon: Icons.folder_open,
                      onTap: () {},
                    ),
                    _MenuBarItem(
                      label: 'Games',
                      icon: Icons.sports_esports,
                      onTap: () => _navigateToLogGame(),
                    ),
                    _MenuBarItem(
                      label: 'Players',
                      icon: Icons.people,
                      onTap: () => _navigateToPlayers(),
                    ),
                    _MenuBarItem(
                      label: 'Stats',
                      icon: Icons.bar_chart,
                      onTap: () {},
                    ),
                    _MenuBarItem(
                      label: 'Help',
                      icon: Icons.help_outline,
                      onTap: () => _showAbout(),
                    ),
                  ],
                ),
              ),

              // Toolbar
              Container(
                width: double.infinity,
                decoration: RetroTheme.raisedBox(
                  color: const Color(0xFFECE9D8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                child: Row(
                  children: [
                    _ToolbarButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back',
                      onTap: () {},
                    ),
                    _ToolbarButton(
                      icon: Icons.arrow_forward,
                      tooltip: 'Forward',
                      onTap: () {},
                    ),
                    const SizedBox(width: 4),
                    Container(width: 1, height: 20, color: const Color(0xFFA0A0A0)),
                    const SizedBox(width: 4),
                    _ToolbarButton(
                      icon: Icons.refresh,
                      tooltip: 'Refresh',
                      onTap: () => setState(() {}),
                    ),
                    _ToolbarButton(
                      icon: Icons.home,
                      tooltip: 'Home',
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    // Address bar
                    Expanded(
                      child: Container(
                        decoration: RetroTheme.sunkenBox(color: Colors.white),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        child: Row(
                          children: [
                            const Icon(Icons.folder_open,
                                size: 14, color: Color(0xFFDAA520)),
                            const SizedBox(width: 6),
                            Text(
                              'C:\\Pool Hall\\Dashboard\\',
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

              // Main content area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      // Left panel - status
                      Expanded(
                        flex: 2,
                        child: Container(
                          decoration: RetroTheme.sunkenBox(),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TABLE STATUS',
                                style: RetroTheme.glowText(
                                  fontSize: 16,
                                  color: RetroTheme.gold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                height: 2,
                                color: RetroTheme.teal,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Table 1: AVAILABLE',
                                style: RetroTheme.glowText(
                                  fontSize: 14,
                                  color: RetroTheme.neonGreen,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No active game',
                                style: TextStyle(
                                  fontFamily: 'Courier',
                                  fontSize: 12,
                                  color: RetroTheme.silver.withAlpha(150),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'CURRENT TIME',
                                style: RetroTheme.glowText(
                                  fontSize: 16,
                                  color: RetroTheme.gold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _LiveClock(),
                              const SizedBox(height: 24),
                              // Player count
                              Text(
                                'ROSTER',
                                style: RetroTheme.glowText(
                                  fontSize: 16,
                                  color: RetroTheme.gold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${storageService.players.length} player(s)',
                                style: RetroTheme.glowText(
                                  fontSize: 14,
                                  color: RetroTheme.brightTeal,
                                ),
                              ),
                              Text(
                                '${storageService.games.length} game(s) logged',
                                style: TextStyle(
                                  fontFamily: 'Courier',
                                  fontSize: 12,
                                  color: RetroTheme.silver.withAlpha(150),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Right panel - quick actions
                      Expanded(
                        flex: 3,
                        child: Container(
                          decoration: RetroTheme.sunkenBox(),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'QUICK START',
                                style: RetroTheme.glowText(
                                  fontSize: 16,
                                  color: RetroTheme.gold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                height: 2,
                                color: RetroTheme.teal,
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _DesktopIcon(
                                    label: 'New Game',
                                    icon: Icons.sports_esports,
                                    onTap: () => _navigateToLogGame(),
                                  ),
                                  _DesktopIcon(
                                    label: 'Players',
                                    icon: Icons.people,
                                    onTap: () => _navigateToPlayers(),
                                  ),
                                  _DesktopIcon(
                                    label: 'Tournament',
                                    icon: Icons.emoji_events,
                                    onTap: () {},
                                  ),
                                  _DesktopIcon(
                                    label: 'Stats',
                                    icon: Icons.bar_chart,
                                    onTap: () {},
                                  ),
                                  _DesktopIcon(
                                    label: 'Export Data',
                                    icon: Icons.save_alt,
                                    onTap: () => storageService.exportAndShare(),
                                  ),
                                  _DesktopIcon(
                                    label: 'Import Data',
                                    icon: Icons.file_open,
                                    onTap: () => _import(),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              // Recent activity
                              if (storageService.games.isNotEmpty) ...[
                                Container(
                                  width: double.infinity,
                                  height: 2,
                                  color: RetroTheme.teal,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'RECENT ACTIVITY',
                                  style: RetroTheme.glowText(
                                    fontSize: 12,
                                    color: RetroTheme.gold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...storageService.games
                                    .reversed
                                    .take(3)
                                    .map((game) {
                                  final winners = game.winnerIds
                                      .map((id) => storageService.getPlayer(id)?.name ?? '?')
                                      .join(' & ');
                                  final losers = game.loserIds
                                      .map((id) => storageService.getPlayer(id)?.name ?? '?')
                                      .join(' & ');
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '$winners beat $losers',
                                      style: TextStyle(
                                        fontFamily: 'Courier',
                                        fontSize: 11,
                                        color:
                                            RetroTheme.silver.withAlpha(180),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Status bar at bottom
              Container(
                width: double.infinity,
                decoration: RetroTheme.sunkenBox(
                  color: const Color(0xFFECE9D8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        size: 12, color: Color(0xFF008000)),
                    const SizedBox(width: 4),
                    const Text(
                      'Ready',
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    Container(width: 1, height: 14, color: const Color(0xFFA0A0A0)),
                    const SizedBox(width: 8),
                    const Icon(Icons.computer, size: 12, color: Colors.black54),
                    const SizedBox(width: 4),
                    const Text(
                      'Basement Pool Hall v1.0.0',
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
        ],
      ),
    );
  }

  void _navigateToPlayers() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayersScreen(storage: storageService),
      ),
    );
  }

  void _navigateToLogGame() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameModeScreen(storage: storageService),
      ),
    );
  }

  Future<void> _import() async {
    final success = await storageService.importFromFile();
    if (!mounted) return;
    await showXpDialog(
      context: context,
      title: success ? 'Import Complete' : 'Import Failed',
      message: success
          ? 'Data imported successfully!'
          : 'Could not read the file.',
      icon: success ? Icons.check_circle : Icons.error,
    );
  }

  void _showAbout() {
    showXpDialog(
      context: context,
      title: 'About Basement Pool Hall',
      message:
          'Basement Pool Hall v1.0.0\n\nTrack your pool games, stats, and rivalries.\n\nBuilt with Flutter.',
      icon: Icons.info,
    );
  }
}

// --- Desktop icon (XP shortcut style) ---

class _DesktopIcon extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DesktopIcon({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_DesktopIcon> createState() => _DesktopIconState();
}

class _DesktopIconState extends State<_DesktopIcon> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: SizedBox(
          width: 80,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _pressed
                      ? RetroTheme.brightTeal.withAlpha(40)
                      : _hovered
                          ? RetroTheme.brightTeal.withAlpha(20)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  border: _hovered
                      ? Border.all(
                          color: RetroTheme.brightTeal.withAlpha(60))
                      : null,
                ),
                child: Icon(
                  widget.icon,
                  size: 32,
                  color: RetroTheme.brightTeal,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: _hovered
                    ? BoxDecoration(
                        color: RetroTheme.brightTeal.withAlpha(30),
                        borderRadius: BorderRadius.circular(2),
                      )
                    : null,
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 10,
                    color: RetroTheme.silver,
                    shadows: [
                      Shadow(
                        color: Colors.black.withAlpha(200),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WindowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _WindowButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: RetroTheme.raisedBox(
          color: const Color(0xFFD4D0C8),
        ),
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

class _MenuBarItem extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuBarItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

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
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: _hovered
              ? BoxDecoration(
                  color: const Color(0xFF316AC5).withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 12, color: Colors.black54),
              const SizedBox(width: 4),
              Text(
                widget.label,
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 12,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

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
            width: 26,
            height: 26,
            decoration: _hovered
                ? RetroTheme.raisedBox(color: const Color(0xFFD4D0C8))
                : null,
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
    _clockStream = Stream.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DateTime>(
      stream: _clockStream,
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        final hour =
            now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
        final period = now.hour >= 12 ? 'PM' : 'AM';
        final time =
            '${hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} $period';
        return Text(
          time,
          style: RetroTheme.glowText(
            fontSize: 22,
            color: RetroTheme.brightTeal,
          ),
        );
      },
    );
  }
}
