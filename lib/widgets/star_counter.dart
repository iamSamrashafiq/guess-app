import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';

/// Animated star count display.
///
/// - Reads [GameController.state.sessionStars] from Provider when [starCount]
///   is not supplied, so it can be dropped anywhere inside the Provider tree.
/// - Accepts an optional [starCount] for standalone use (e.g. HomeScreen
///   reading from ProgressStore).
/// - Bounces the star icon with [AnimatedScale] whenever the count changes
///   (Req 11.5).
/// - Shows a brief star-burst celebration overlay when the count is a
///   non-zero multiple of 10 (Req 9.4).
///
/// Satisfies Requirements 9.2, 9.3, 9.4, 11.5.
class StarCounter extends StatefulWidget {
  /// Optional explicit star count. When null the widget reads from
  /// [GameController] via Provider.
  final int? starCount;

  const StarCounter({super.key, this.starCount});

  @override
  State<StarCounter> createState() => _StarCounterState();
}

class _StarCounterState extends State<StarCounter>
    with TickerProviderStateMixin {
  // ── bounce animation ──────────────────────────────────────────────────────
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;

  // ── star-burst overlay ────────────────────────────────────────────────────
  late final AnimationController _burstCtrl;
  late final Animation<double> _burstFade;

  int _prevCount = -1;
  bool _showBurst = false;

  @override
  void initState() {
    super.initState();

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.5), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.5, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeOut));

    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _burstFade = CurvedAnimation(parent: _burstCtrl, curve: Curves.easeOut);

    _burstCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) setState(() => _showBurst = false);
      }
    });
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _burstCtrl.dispose();
    super.dispose();
  }

  void _handleCountChange(int newCount) {
    if (newCount == _prevCount) return;

    // Bounce on every change (Req 11.5)
    _bounceCtrl.forward(from: 0);

    // Star-burst on milestone (Req 9.4)
    if (newCount > 0 && newCount % 10 == 0) {
      setState(() => _showBurst = true);
      _burstCtrl.forward(from: 0);
    }

    _prevCount = newCount;
  }

  @override
  Widget build(BuildContext context) {
    final int count;
    if (widget.starCount != null) {
      count = widget.starCount!;
    } else {
      count = context.select<GameController, int>(
        (gc) => gc.state.sessionStars,
      );
    }

    _handleCountChange(count);

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // ── main counter row ────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bouncing star icon (Req 11.5)
              AnimatedBuilder(
                animation: _bounceAnim,
                builder: (_, __) => Transform.scale(
                  scale: _bounceAnim.value,
                  child: const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFD600), // sunnyYellow
                    size: 32,
                    shadows: [Shadow(color: Color(0xFFFF6D00), blurRadius: 8)],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Animated number switcher (Req 9.2)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Text(
                  '$count',
                  key: ValueKey(count),
                  style: GoogleFonts.fredoka(
                    fontSize: 28,
                    color: Colors.white,
                    shadows: const [
                      Shadow(blurRadius: 4, color: Colors.black38),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── star-burst milestone overlay (Req 9.4) ─────────────────────────
        if (_showBurst)
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: ReverseAnimation(_burstFade),
                child: const _StarBurstPainter(),
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Star-burst overlay widget
// ─────────────────────────────────────────────────────────────────────────────

class _StarBurstPainter extends StatefulWidget {
  const _StarBurstPainter();

  @override
  State<_StarBurstPainter> createState() => _StarBurstPainterState();
}

class _StarBurstPainterState extends State<_StarBurstPainter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_BurstParticle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _particles = List.generate(16, (_) => _BurstParticle(rng));

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _BurstCustomPainter(_particles, _ctrl.value),
        size: Size.infinite,
      ),
    );
  }
}

class _BurstParticle {
  final double angle;
  final double speed;
  final double size;
  final Color color;

  _BurstParticle(Random rng)
    : angle = rng.nextDouble() * 2 * pi,
      speed = 60 + rng.nextDouble() * 80,
      size = 6 + rng.nextDouble() * 10,
      color = _kBurstColors[rng.nextInt(_kBurstColors.length)];
}

const _kBurstColors = [
  Color(0xFFFF2D78), // hotPink
  Color(0xFF2979FF), // electricBlue
  Color(0xFFFFD600), // sunnyYellow
  Color(0xFF76FF03), // limeGreen
  Color(0xFFFF6D00), // orange
  Color(0xFFD500F9), // purple
];

class _BurstCustomPainter extends CustomPainter {
  final List<_BurstParticle> particles;
  final double progress; // 0.0 → 1.0

  _BurstCustomPainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final dist = p.speed * progress;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final pos = center + Offset(cos(p.angle) * dist, sin(p.angle) * dist);

      paint.color = p.color.withValues(alpha: opacity);

      _drawStar(canvas, paint, pos, p.size * (1 - progress * 0.5));
    }
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double radius) {
    const points = 5;
    final innerRadius = radius * 0.45;
    final path = Path();

    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : innerRadius;
      final angle = (i * pi / points) - pi / 2;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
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
  bool shouldRepaint(_BurstCustomPainter old) => old.progress != progress;
}
