import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// App color constants (mirrors app_theme.dart AppColors)
const _hotPink = Color(0xFFFF2D78);
const _electricBlue = Color(0xFF2979FF);
const _sunnyYellow = Color(0xFFFFD600);
const _limeGreen = Color(0xFF76FF03);
const _orange = Color(0xFFFF6D00);
const _purple = Color(0xFFD500F9);

/// A pair of gradient color stops used for background cycling.
const _gradientPairs = [
  [_hotPink, _electricBlue],
  [_sunnyYellow, _limeGreen],
  [_orange, _purple],
  [_electricBlue, _hotPink],
];

/// A single floating particle (star or circle).
class _Particle {
  double x; // 0.0–1.0 relative to canvas width
  double y; // 0.0–1.0 relative to canvas height
  double vx; // horizontal drift per second (relative)
  double vy; // vertical drift per second (relative)
  double opacity;
  double radius;
  bool isStar;
  Color color;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.opacity,
    required this.radius,
    required this.isStar,
    required this.color,
  });
}

/// Animated background widget with 25 floating star/circle particles and a
/// slowly cycling gradient. Satisfies Requirement 11.4 — does NOT obscure
/// gameplay elements (rendered behind all other content via Stack).
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  static const _particleCount = 25;

  late final AnimationController _gradientController;
  late final Ticker _ticker;
  late final List<_Particle> _particles;

  Duration _lastTickTime = Duration.zero;

  // Gradient animation value (0.0 → 1.0, then reverses)
  double get _gradientT => _gradientController.value;

  @override
  void initState() {
    super.initState();

    _particles = _buildParticles();

    // Gradient cycles over 4 seconds, reversing back and forth.
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Ticker drives particle position updates every frame.
    _ticker = createTicker(_onTick)..start();
  }

  List<_Particle> _buildParticles() {
    final rng = Random();
    const colors = [
      _hotPink,
      _electricBlue,
      _sunnyYellow,
      _limeGreen,
      _orange,
      _purple,
    ];

    return List.generate(_particleCount, (_) {
      return _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        // Slow drift: ±2–5% of screen per second
        vx: (rng.nextDouble() * 0.03 + 0.01) * (rng.nextBool() ? 1 : -1),
        vy: (rng.nextDouble() * 0.03 + 0.01) * (rng.nextBool() ? 1 : -1),
        opacity: rng.nextDouble() * 0.4 + 0.2, // 0.2–0.6
        radius: rng.nextDouble() * 6 + 4, // 4–10 logical px
        isStar: rng.nextBool(),
        color: colors[rng.nextInt(colors.length)],
      );
    });
  }

  void _onTick(Duration elapsed) {
    if (_lastTickTime == Duration.zero) {
      _lastTickTime = elapsed;
      return;
    }

    final dt = (elapsed - _lastTickTime).inMicroseconds / 1e6; // seconds
    _lastTickTime = elapsed;

    bool changed = false;
    for (final p in _particles) {
      final nx = (p.x + p.vx * dt) % 1.0;
      final ny = (p.y + p.vy * dt) % 1.0;
      // Wrap negatives
      p.x = nx < 0 ? nx + 1.0 : nx;
      p.y = ny < 0 ? ny + 1.0 : ny;
      changed = true;
    }

    if (changed && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _gradientController.dispose();
    super.dispose();
  }

  /// Interpolate between two gradient pairs based on [_gradientT].
  List<Color> _currentGradientColors() {
    final t = _gradientT;
    // Map t (0–1) across the gradient pairs
    final totalPairs = _gradientPairs.length - 1;
    final scaled = t * totalPairs;
    final idx = scaled.floor().clamp(0, totalPairs - 1);
    final localT = scaled - idx;

    final a = _gradientPairs[idx];
    final b = _gradientPairs[idx + 1];

    return [Color.lerp(a[0], b[0], localT)!, Color.lerp(a[1], b[1], localT)!];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _gradientController,
      builder: (context, child) {
        return CustomPaint(
          painter: _BackgroundPainter(
            particles: _particles,
            gradientColors: _currentGradientColors(),
          ),
          child: child,
        );
      },
      child: Container(), // sized by parent Stack
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final List<_Particle> particles;
  final List<Color> gradientColors;

  _BackgroundPainter({required this.particles, required this.gradientColors});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw gradient background
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradientColors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      gradientPaint,
    );

    // Draw particles
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;

      final cx = p.x * size.width;
      final cy = p.y * size.height;

      if (p.isStar) {
        _drawStar(canvas, Offset(cx, cy), p.radius, paint);
      } else {
        canvas.drawCircle(Offset(cx, cy), p.radius, paint);
      }
    }
  }

  /// Draws a 5-pointed star centred at [center] with outer radius [r].
  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    const points = 5;
    final innerR = r * 0.45;
    final path = Path();

    for (int i = 0; i < points * 2; i++) {
      final angle = (pi / points) * i - pi / 2;
      final radius = i.isEven ? r : innerR;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) {
    // Repaint when particle state or gradient changes
    return oldDelegate.particles != particles ||
        oldDelegate.gradientColors != gradientColors;
  }
}
