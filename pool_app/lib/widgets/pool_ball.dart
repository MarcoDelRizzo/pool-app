import 'package:flutter/material.dart';

/// Classic pool ball colors by number
class PoolBallColors {
  PoolBallColors._();

  static const Map<int, Color> solidColors = {
    1: Color(0xFFFFD700), // Yellow
    2: Color(0xFF0000CC), // Blue
    3: Color(0xFFCC0000), // Red
    4: Color(0xFF4B0082), // Purple
    5: Color(0xFFFF6600), // Orange
    6: Color(0xFF006600), // Green
    7: Color(0xFF800000), // Maroon
    8: Color(0xFF1A1A1A), // Black
    9: Color(0xFFFFD700), // Yellow stripe
    10: Color(0xFF0000CC), // Blue stripe
    11: Color(0xFFCC0000), // Red stripe
    12: Color(0xFF4B0082), // Purple stripe
    13: Color(0xFFFF6600), // Orange stripe
    14: Color(0xFF006600), // Green stripe
    15: Color(0xFF800000), // Maroon stripe
  };

  static bool isStriped(int number) => number >= 9 && number <= 15;
}

/// Renders a pool ball with number, proper color, and stripe if applicable
class PoolBall extends StatelessWidget {
  final int number;
  final double size;
  final bool selected;
  final bool dimmed;

  const PoolBall({
    super.key,
    required this.number,
    this.size = 36,
    this.selected = false,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = PoolBallColors.solidColors[number] ?? const Color(0xFF808080);
    final isStriped = PoolBallColors.isStriped(number);

    return Opacity(
      opacity: dimmed ? 0.4 : 1.0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: selected
              ? Border.all(color: const Color(0xFF00FF88), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(80),
              blurRadius: 3,
              offset: const Offset(1, 2),
            ),
            if (selected)
              BoxShadow(
                color: const Color(0xFF00FF88).withAlpha(60),
                blurRadius: 8,
                spreadRadius: 1,
              ),
          ],
        ),
        child: ClipOval(
          child: CustomPaint(
            size: Size(size, size),
            painter: _PoolBallPainter(
              number: number,
              color: color,
              isStriped: isStriped,
            ),
          ),
        ),
      ),
    );
  }
}

class _PoolBallPainter extends CustomPainter {
  final int number;
  final Color color;
  final bool isStriped;

  _PoolBallPainter({
    required this.number,
    required this.color,
    required this.isStriped,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    if (isStriped) {
      // White base
      canvas.drawCircle(
          center, radius, Paint()..color = Colors.white);
      // Colored stripe band across middle
      final stripePaint = Paint()..color = color;
      final stripeRect = Rect.fromCenter(
        center: center,
        width: size.width,
        height: size.height * 0.5,
      );
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));
      canvas.drawRect(stripeRect, stripePaint);
      canvas.restore();
    } else {
      // Solid color
      canvas.drawCircle(center, radius, Paint()..color = color);
    }

    // Glossy highlight
    final highlightCenter = Offset(center.dx - radius * 0.25, center.dy - radius * 0.25);
    canvas.drawCircle(
      highlightCenter,
      radius * 0.35,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha(140),
            Colors.white.withAlpha(0),
          ],
        ).createShader(Rect.fromCircle(center: highlightCenter, radius: radius * 0.35)),
    );

    // Number circle (white dot with number)
    final dotRadius = radius * 0.35;
    canvas.drawCircle(
      center,
      dotRadius,
      Paint()..color = Colors.white,
    );

    // Number text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '$number',
        style: TextStyle(
          fontSize: radius * 0.45,
          fontWeight: FontWeight.w900,
          color: Colors.black,
          fontFamily: 'Arial',
          height: 1.1,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _PoolBallPainter oldDelegate) =>
      oldDelegate.number != number ||
      oldDelegate.color != color ||
      oldDelegate.isStriped != isStriped;
}
