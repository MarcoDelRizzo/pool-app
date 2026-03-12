import 'dart:math';

class TeamNameGenerator {
  TeamNameGenerator._();

  static final _random = Random();

  static const _adjectives = [
    'Midnight', 'Blazing', 'Neon', 'Electric', 'Smoky',
    'Downtown', 'Cosmic', 'Basement', 'Velvet', 'Chrome',
    'Rusty', 'Golden', 'Silver', 'Shadow', 'Thunder',
    'Lucky', 'Reckless', 'Slick', 'Dusty', 'Smooth',
    'Wild', 'Frosty', 'Turbo', 'Radical', 'Retro',
    'Pixel', 'Dial-Up', 'Y2K', 'AFK', 'LAN Party',
  ];

  static const _nouns = [
    'Sharks', 'Hustlers', 'Breakers', 'Aces', 'Scratchers',
    'Bankers', 'Stripes', 'Solids', 'Knights', 'Wolves',
    'Cobras', 'Panthers', 'Legends', 'Mavericks', 'Raiders',
    'Cue Tips', 'Rail Riders', 'Corner Pockets', 'Side Spins', 'Eight Balls',
    'Chalkers', 'Racks', 'Run-Outs', 'Masse Masters', 'Break Kings',
    'Dial Tones', 'Blue Screens', 'Defraggers', 'Screensavers', 'Clippy Crew',
  ];

  static String generate() {
    final adj = _adjectives[_random.nextInt(_adjectives.length)];
    final noun = _nouns[_random.nextInt(_nouns.length)];
    return '$adj $noun';
  }

  static (String, String) generatePair() {
    final a = generate();
    String b = generate();
    // Make sure they're different
    while (b == a) {
      b = generate();
    }
    return (a, b);
  }
}
