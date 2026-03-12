import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';
import 'home_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _titleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _titleFade;
  bool _showPlayButton = false;

  // Scanline effect
  late Timer _scanlineTimer;
  double _scanlineOffset = 0;

  @override
  void initState() {
    super.initState();

    // Title fade-in
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _titleFade = CurvedAnimation(
      parent: _titleController,
      curve: Curves.easeIn,
    );
    _titleController.forward();

    // Show play button after title animates
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() => _showPlayButton = true);
      }
    });

    // Pulse animation for the PLAY button
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // CRT scanline scroll
    _scanlineTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (mounted) {
        setState(() => _scanlineOffset += 2);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _titleController.dispose();
    _scanlineTimer.cancel();
    super.dispose();
  }

  void _onPlay() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RetroTheme.darkBg,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.8,
                colors: [
                  Color(0xFF0D1B2A),
                  Color(0xFF0A0A2E),
                  Color(0xFF050510),
                ],
              ),
            ),
          ),

          // Animated grid lines (bowling alley floor feel)
          CustomPaint(
            size: Size.infinite,
            painter: _GridPainter(),
          ),

          // CRT scanline overlay
          CustomPaint(
            size: Size.infinite,
            painter: _ScanlinePainter(offset: _scanlineOffset),
          ),

          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                FadeTransition(
                  opacity: _titleFade,
                  child: Column(
                    children: [
                      // Pool ball icon made with text
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.3, -0.3),
                            colors: [
                              Color(0xFFFFFFFF),
                              Color(0xFFC0C0C0),
                              Color(0xFF606060),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: RetroTheme.neonGreen.withAlpha(80),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '8',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF1A1A1A),
                              fontFamily: 'Courier',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'BASEMENT',
                        style: RetroTheme.glowText(
                          fontSize: 18,
                          color: RetroTheme.silver,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'POOL HALL',
                        style: RetroTheme.glowText(
                          fontSize: 42,
                          color: RetroTheme.neonGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Decorative line
                      Container(
                        width: 200,
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              RetroTheme.neonGreen.withAlpha(0),
                              RetroTheme.neonGreen,
                              RetroTheme.neonGreen.withAlpha(0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

                // PLAY button
                AnimatedOpacity(
                  opacity: _showPlayButton ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 800),
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: child,
                      );
                    },
                    child: GestureDetector(
                      onTap: _onPlay,
                      child: Container(
                        decoration: RetroTheme.raisedBox(
                          color: const Color(0xFFD4D0C8),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 48,
                            vertical: 16,
                          ),
                          child: const Text(
                            'P L A Y',
                            style: TextStyle(
                              fontFamily: 'Courier',
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: Color(0xFF000000),
                              letterSpacing: 4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Subtitle
                AnimatedOpacity(
                  opacity: _showPlayButton ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    'CLICK TO START',
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 12,
                      color: RetroTheme.silver.withAlpha(120),
                      letterSpacing: 6,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Version tag bottom-right
          Positioned(
            bottom: 12,
            right: 16,
            child: Text(
              'v1.0.0',
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 10,
                color: RetroTheme.darkSilver.withAlpha(100),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a subtle perspective grid
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = RetroTheme.teal.withAlpha(25)
      ..strokeWidth = 1;

    // Vertical lines
    const spacing = 60.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    // Horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// CRT scanline effect
class _ScanlinePainter extends CustomPainter {
  final double offset;
  _ScanlinePainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withAlpha(30);
    for (double y = (offset % 4); y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.offset != offset;
}
