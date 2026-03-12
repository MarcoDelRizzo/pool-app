import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import '../models/player.dart';
import '../services/storage_service.dart';
import '../widgets/retro_icons.dart';
import '../widgets/xp_widgets.dart';

class CreatePlayerScreen extends StatefulWidget {
  final StorageService storage;
  final Player? editPlayer; // null = create mode, non-null = edit mode

  const CreatePlayerScreen({
    super.key,
    required this.storage,
    this.editPlayer,
  });

  @override
  State<CreatePlayerScreen> createState() => _CreatePlayerScreenState();
}

class _CreatePlayerScreenState extends State<CreatePlayerScreen> {
  final _nameController = TextEditingController();
  int _selectedIconIndex = 0;

  bool get _isEditing => widget.editPlayer != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.editPlayer!.name;
      // Find the matching icon index
      final idx = RetroIcons.all.indexWhere(
          (e) => e.icon.codePoint == widget.editPlayer!.iconCodePoint);
      if (idx != -1) _selectedIconIndex = idx;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      await showXpDialog(
        context: context,
        title: 'Error',
        message: 'Please enter a player name.',
        icon: Icons.error,
      );
      return;
    }

    final icon = RetroIcons.all[_selectedIconIndex];

    if (_isEditing) {
      widget.editPlayer!.name = name;
      widget.editPlayer!.iconCodePoint = icon.icon.codePoint;
      await widget.storage.updatePlayer(widget.editPlayer!);
    } else {
      final player = Player(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        iconCodePoint: icon.icon.codePoint,
      );
      await widget.storage.addPlayer(player);
    }

    if (mounted) Navigator.pop(context);
  }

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
                Icon(
                  _isEditing ? Icons.edit : Icons.person_add,
                  size: 18,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  _isEditing ? 'Edit Player' : 'New Player Wizard',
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
                      child: Text(
                        'X',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content area
          Expanded(
            child: Container(
              color: const Color(0xFFECE9D8),
              child: Row(
                children: [
                  // Left sidebar — wizard style with blue gradient
                  Container(
                    width: 160,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF0A246A),
                          Color(0xFF3A6EA5),
                          Color(0xFF5B9FD6),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        // Large preview of selected icon
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              border: Border.all(
                                  color: Colors.white.withAlpha(80)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              RetroIcons.all[_selectedIconIndex].icon,
                              size: 48,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            RetroIcons.all[_selectedIconIndex].label,
                            style: const TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Step 1 of 1',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 10,
                            color: Colors.white54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Player Setup',
                          style: TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing
                                ? 'Edit Player Properties'
                                : 'Welcome to the New Player Wizard',
                            style: const TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0A246A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isEditing
                                ? 'Modify the player name or icon below.'
                                : 'This wizard will help you add a new player to the Pool Hall.',
                            style: const TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 1,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 20),

                          // Name field
                          XpTextField(
                            controller: _nameController,
                            label: 'Player Name:',
                            hintText: 'Enter name...',
                          ),

                          const SizedBox(height: 24),

                          // Icon picker
                          const Text(
                            'Choose an Icon:',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration:
                                RetroTheme.sunkenBox(color: Colors.white),
                            height: 260,
                            child: GridView.builder(
                              padding: const EdgeInsets.all(8),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 8,
                                mainAxisSpacing: 4,
                                crossAxisSpacing: 4,
                              ),
                              itemCount: RetroIcons.all.length,
                              itemBuilder: (context, index) {
                                final entry = RetroIcons.all[index];
                                final selected = index == _selectedIconIndex;
                                return GestureDetector(
                                  onTap: () => setState(
                                      () => _selectedIconIndex = index),
                                  child: Container(
                                    decoration: selected
                                        ? BoxDecoration(
                                            color: const Color(0xFF316AC5),
                                            border: Border.all(
                                                color:
                                                    const Color(0xFF316AC5)),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          )
                                        : BoxDecoration(
                                            border: Border.all(
                                                color: Colors.transparent),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                    child: Tooltip(
                                      message: entry.label,
                                      child: Icon(
                                        entry.icon,
                                        size: 22,
                                        color: selected
                                            ? Colors.white
                                            : const Color(0xFF0A246A),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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
                  label: _isEditing ? 'Save' : 'Finish',
                  icon: Icons.check,
                  onTap: _save,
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
