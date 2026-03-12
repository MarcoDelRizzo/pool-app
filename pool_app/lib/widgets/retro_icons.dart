import 'package:flutter/material.dart';

/// Curated set of Material icons that give off XP / early-2000s energy.
/// Each entry has a label for the picker and a codepoint.
class RetroIcons {
  RetroIcons._();

  static const List<RetroIconEntry> all = [
    // Classic desktop / computing
    RetroIconEntry(Icons.computer, 'Computer'),
    RetroIconEntry(Icons.desktop_windows, 'Desktop'),
    RetroIconEntry(Icons.mouse, 'Mouse'),
    RetroIconEntry(Icons.keyboard, 'Keyboard'),
    RetroIconEntry(Icons.monitor, 'Monitor'),
    RetroIconEntry(Icons.save, 'Floppy Disk'),
    RetroIconEntry(Icons.folder, 'Folder'),
    RetroIconEntry(Icons.folder_open, 'Open Folder'),
    RetroIconEntry(Icons.print, 'Printer'),
    RetroIconEntry(Icons.scanner, 'Scanner'),

    // Games / fun
    RetroIconEntry(Icons.sports_esports, 'Controller'),
    RetroIconEntry(Icons.videogame_asset, 'Arcade'),
    RetroIconEntry(Icons.casino, 'Dice'),
    RetroIconEntry(Icons.extension, 'Puzzle'),
    RetroIconEntry(Icons.smart_toy, 'Robot'),
    RetroIconEntry(Icons.rocket_launch, 'Rocket'),
    RetroIconEntry(Icons.local_fire_department, 'Fire'),
    RetroIconEntry(Icons.bolt, 'Lightning'),
    RetroIconEntry(Icons.star, 'Star'),
    RetroIconEntry(Icons.emoji_events, 'Trophy'),

    // People / avatars
    RetroIconEntry(Icons.face, 'Smiley'),
    RetroIconEntry(Icons.face_2, 'Face 2'),
    RetroIconEntry(Icons.face_3, 'Face 3'),
    RetroIconEntry(Icons.face_4, 'Face 4'),
    RetroIconEntry(Icons.face_5, 'Face 5'),
    RetroIconEntry(Icons.face_6, 'Face 6'),
    RetroIconEntry(Icons.sentiment_very_satisfied, 'Happy'),
    RetroIconEntry(Icons.mood, 'Mood'),
    RetroIconEntry(Icons.psychology, 'Brain'),
    RetroIconEntry(Icons.person, 'Person'),

    // Objects / retro vibes
    RetroIconEntry(Icons.headphones, 'Headphones'),
    RetroIconEntry(Icons.music_note, 'Music'),
    RetroIconEntry(Icons.album, 'CD'),
    RetroIconEntry(Icons.radio, 'Radio'),
    RetroIconEntry(Icons.tv, 'TV'),
    RetroIconEntry(Icons.phone, 'Phone'),
    RetroIconEntry(Icons.mail, 'Mail'),
    RetroIconEntry(Icons.attach_file, 'Paperclip'),
    RetroIconEntry(Icons.build, 'Wrench'),
    RetroIconEntry(Icons.handyman, 'Tools'),

    // Nature / misc
    RetroIconEntry(Icons.pets, 'Paw'),
    RetroIconEntry(Icons.bug_report, 'Bug'),
    RetroIconEntry(Icons.eco, 'Leaf'),
    RetroIconEntry(Icons.wb_sunny, 'Sun'),
    RetroIconEntry(Icons.nightlight_round, 'Moon'),
    RetroIconEntry(Icons.ac_unit, 'Snowflake'),
    RetroIconEntry(Icons.water_drop, 'Droplet'),
    RetroIconEntry(Icons.diamond, 'Diamond'),
    RetroIconEntry(Icons.shield, 'Shield'),
    RetroIconEntry(Icons.flag, 'Flag'),

    // Pool / sports themed
    RetroIconEntry(Icons.sports_bar, 'Beer'),
    RetroIconEntry(Icons.sports, 'Whistle'),
    RetroIconEntry(Icons.military_tech, 'Medal'),
    RetroIconEntry(Icons.workspace_premium, 'Premium'),
    RetroIconEntry(Icons.local_bar, 'Cocktail'),
    RetroIconEntry(Icons.nightlife, 'Nightlife'),
    RetroIconEntry(Icons.celebration, 'Party'),
    RetroIconEntry(Icons.auto_awesome, 'Sparkle'),
    RetroIconEntry(Icons.flash_on, 'Flash'),
    RetroIconEntry(Icons.whatshot, 'Hot'),
  ];

  static IconData fromCodePoint(int codePoint) {
    return IconData(codePoint, fontFamily: 'MaterialIcons');
  }
}

class RetroIconEntry {
  final IconData icon;
  final String label;
  const RetroIconEntry(this.icon, this.label);
}
