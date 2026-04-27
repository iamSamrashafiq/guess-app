import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';

/// Confetti celebration overlay shown when the player spells a word correctly.
///
/// Watches [GameController] and triggers a 2.5-second confetti burst whenever
/// [GameState.isCorrect] flips to `true`. The [ConfettiController] is disposed
/// automatically in [dispose].
///
/// Satisfies Requirements 4.1 and 12.4.
class ConfettiOverlay extends StatefulWidget {
  final Widget child;

  const ConfettiOverlay({super.key, required this.child});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  late final ConfettiController _controller;
  bool _wasCorrect = false;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(
      duration: const Duration(milliseconds: 2500),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = context.select<GameController, bool>(
      (gc) => gc.state.isCorrect,
    );

    // Trigger burst when isCorrect flips from false → true.
    if (isCorrect && !_wasCorrect) {
      _controller.play();
    }
    _wasCorrect = isCorrect;

    return Stack(
      children: [
        widget.child,
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _controller,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            maxBlastForce: 20,
            minBlastForce: 8,
            emissionFrequency: 0.05,
            gravity: 0.2,
            colors: const [
              Color(0xFFFF2D78), // hot pink
              Color(0xFF2979FF), // electric blue
              Color(0xFFFFD600), // sunny yellow
              Color(0xFF76FF03), // lime green
              Color(0xFFFF6D00), // orange
              Color(0xFFD500F9), // purple
            ],
          ),
        ),
      ],
    );
  }
}
