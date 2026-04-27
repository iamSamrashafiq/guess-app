import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../controllers/game_controller.dart';
import '../widgets/animated_background.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/gif_display.dart';
import 'home_screen.dart';

/// Result screen — shown after a correct answer.
/// Displays the word, animated star row, and navigation buttons.
/// Satisfies Requirements 13.3, 9.2.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameController>().state;
    final gc = context.read<GameController>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                // GIF of the word just spelled
                GifDisplay(
                  key: ValueKey(state.currentWord.gifAsset),
                  gifAsset: state.currentWord.gifAsset,
                  word: state.currentWord.word,
                ),
                const SizedBox(height: 20),
                // Word text with rainbow gradient
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      AppColors.hotPink,
                      AppColors.orange,
                      AppColors.sunnyYellow,
                      AppColors.limeGreen,
                      AppColors.electricBlue,
                      AppColors.purple,
                    ],
                  ).createShader(bounds),
                  child: Text(
                    state.currentWord.word.toUpperCase(),
                    style: GoogleFonts.fredoka(
                      fontSize: 48,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black38),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Animated star row
                _StarRow(starCount: state.sessionStars),
                const SizedBox(height: 40),
                // Next Word button
                BouncyButton(
                  onTap: () {
                    gc.startNextRound();
                    Navigator.of(context).pop();
                  },
                  child: _ActionButton(
                    label: 'Next Word ▶',
                    gradient: const LinearGradient(
                      colors: [AppColors.limeGreen, AppColors.electricBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Home button
                BouncyButton(
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  child: _ActionButton(
                    label: 'Home 🏠',
                    gradient: const LinearGradient(
                      colors: [AppColors.hotPink, AppColors.purple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated star row — shows up to 5 stars, fills in with bounce (Req 9.2)
// ─────────────────────────────────────────────────────────────────────────────

class _StarRow extends StatefulWidget {
  const _StarRow({required this.starCount});

  final int starCount;

  @override
  State<_StarRow> createState() => _StarRowState();
}

class _StarRowState extends State<_StarRow> with TickerProviderStateMixin {
  static const _displayCount = 5;
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _scales;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      _displayCount,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );
    _scales = _controllers.map((ctrl) {
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.4), weight: 50),
        TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.9), weight: 25),
        TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 25),
      ]).animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOut));
    }).toList();

    // Stagger the star fill animations
    for (int i = 0; i < _displayCount; i++) {
      Future.delayed(Duration(milliseconds: 150 * i), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show last 5 stars earned (or fewer if total < 5)
    final filled = widget.starCount.clamp(0, _displayCount);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_displayCount, (i) {
        final isFilled = i < filled;
        return AnimatedBuilder(
          animation: _scales[i],
          builder: (_, __) => Transform.scale(
            scale: _scales[i].value,
            child: Icon(
              isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isFilled ? const Color(0xFFFFD600) : Colors.white38,
              size: 48,
              shadows: isFilled
                  ? const [Shadow(color: Color(0xFFFF6D00), blurRadius: 12)]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable action button
// ─────────────────────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.gradient});

  final String label;
  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.fredoka(
          fontSize: 28,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
