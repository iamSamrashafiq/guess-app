import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../services/voice_engine.dart';
import 'bouncy_button.dart';

/// Rainbow gradient pairs — one per tile index (cycles).
const List<List<Color>> _kTileGradients = [
  [Color(0xFFFF2D78), Color(0xFFFF6D00)], // pink→orange
  [Color(0xFFFF6D00), Color(0xFFFFD600)], // orange→yellow
  [Color(0xFFFFD600), Color(0xFF76FF03)], // yellow→lime
  [Color(0xFF76FF03), Color(0xFF00E5FF)], // lime→cyan
  [Color(0xFF00E5FF), Color(0xFF2979FF)], // cyan→blue
  [Color(0xFF2979FF), Color(0xFFD500F9)], // blue→purple
  [Color(0xFFD500F9), Color(0xFFFF2D78)], // purple→pink
];

/// A draggable letter tile with a rainbow gradient, depth shadow, and
/// a bouncy scale animation on tap.
///
/// [letter] — the character to display.
/// [index]  — position in the tile pool; drives the gradient colour.
class LetterTile extends StatelessWidget {
  const LetterTile({super.key, required this.letter, required this.index});

  final String letter;
  final int index;

  List<Color> get _gradient => _kTileGradients[index % _kTileGradients.length];

  @override
  Widget build(BuildContext context) {
    final voiceEngine = context.read<VoiceEngine>();

    return Draggable<String>(
      data: letter,
      feedback: _TileWidget(letter: letter, gradient: _gradient, scale: 1.15),
      childWhenDragging: _TileWidget(
        letter: letter,
        gradient: _gradient,
        opacity: 0.3,
      ),
      onDragStarted: () => voiceEngine.speakLetter(letter),
      child: BouncyButton(
        onTap: () {
          voiceEngine.speakLetter(letter);
          // Place into the next empty slot on tap
          final gc = context.read<GameController>();
          final nextEmpty = gc.state.slots.indexOf(null);
          if (nextEmpty != -1) {
            gc.onLetterDropped(nextEmpty, letter);
          }
        },
        child: _TileWidget(letter: letter, gradient: _gradient),
      ),
    );
  }
}

/// Internal tile visual — a gradient rounded square with a letter label.
class _TileWidget extends StatelessWidget {
  const _TileWidget({
    required this.letter,
    required this.gradient,
    this.scale = 1.0,
    this.opacity = 1.0,
  });

  final String letter;
  final List<Color> gradient;
  final double scale;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 6,
                offset: Offset(2, 4),
              ),
              BoxShadow(
                color: Colors.white24,
                blurRadius: 2,
                offset: Offset(-1, -1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            letter.toUpperCase(),
            style: GoogleFonts.fredoka(
              fontSize: 32,
              color: Colors.white,
              shadows: const [
                Shadow(
                  blurRadius: 3,
                  color: Colors.black38,
                  offset: Offset(1, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
