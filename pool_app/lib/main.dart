import 'package:flutter/material.dart';
import 'theme/retro_theme.dart';
import 'screens/intro_screen.dart';
import 'services/storage_service.dart';

final storageService = StorageService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await storageService.load();
  runApp(const PoolApp());
}

class PoolApp extends StatelessWidget {
  const PoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basement Pool Hall',
      debugShowCheckedModeBanner: false,
      theme: RetroTheme.theme,
      home: const IntroScreen(),
    );
  }
}
