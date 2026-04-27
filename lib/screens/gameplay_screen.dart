import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../models/difficulty_level.dart';
import '../models/game_state.dart';
import '../widgets/animated_background.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gif_display.dart';
import '../widgets/letter_tile.dart';
import '../widgets/spelling_slot.dart';
import '../widgets/star_counter.dart';
import 'result_screen.dart';

/// Gameplay screen — full round loop: GIF → tiles → drag → feedback.
/// Satisfies Requirements 1.2, 3.1, 3.5, 3.6, 5.1, 6.1, 6.3, 13.2, 13.4.
class GameplayScreen extends StatelessWidget {
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBackground(),
          ConfettiOverlay(child: SafeArea(child: _GameplayBody())),
        ],
      ),
    );
  }
}

class _GameplayBody extends StatefulWidget {
  @override
  State<_GameplayBody> createState() => _GameplayBodyState();
}

class _GameplayBodyState extends State<_GameplayBody>
    with TickerProviderStateMixin {
  // Shake animation for incorrect answer
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  bool _wasIncorrect = false;
  bool _wasCorrect = false;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // 0 → 10 → -10 → 8 → -8 → 0
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _triggerShakeIfNeeded(bool isIncorrect) {
    if (isIncorrect && !_wasIncorrect) {
      _shakeCtrl.forward(from: 0);
    }
    _wasIncorrect = isIncorrect;
  }

  void _navigateToResultIfNeeded(BuildContext context, bool isCorrect) {
    if (isCorrect && !_wasCorrect) {
      // Capture navigator before the async gap to avoid BuildContext issues
      final navigator = Navigator.of(context);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          navigator.push(
            MaterialPageRoute(builder: (_) => const ResultScreen()),
          );
        }
      });
    }
    _wasCorrect = isCorrect;
  }

  Future<bool> _onWillPop(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2979FF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Leave game?',
          style: GoogleFonts.fredoka(
            fontSize: 28,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Your progress on this word will be lost.',
          style: GoogleFonts.nunito(fontSize: 18, color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Stay',
              style: GoogleFonts.fredoka(fontSize: 22, color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Leave',
              style: GoogleFonts.fredoka(
                fontSize: 22,
                color: const Color(0xFFFFD600),
              ),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameController>().state;
    _triggerShakeIfNeeded(state.isIncorrect);
    _navigateToResultIfNeeded(context, state.isCorrect);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Column(
        children: [
          // Top bar: back + stars + mute
          _TopBar(isMuted: state.isMuted),
          const SizedBox(height: 8),
          // GIF display — keyed so it re-animates on new word
          GifDisplay(
            key: ValueKey(state.currentWord.gifAsset),
            gifAsset: state.currentWord.gifAsset,
            word: state.currentWord.word,
          ),
          const SizedBox(height: 16),
          // Spelling slots row with shake
          AnimatedBuilder(
            animation: _shakeAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(_shakeAnim.value, 0),
              child: child,
            ),
            child: _SlotsRow(state: state),
          ),
          const SizedBox(height: 16),
          // Letter tile area
          Expanded(child: _TileArea(state: state)),
          // Hint button (hidden on Hard)
          if (state.difficulty.hintVisible) _HintButton(state: state),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top bar
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.isMuted});

  final bool isMuted;

  Future<bool> _confirmLeave(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2979FF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Leave game?',
          style: GoogleFonts.fredoka(
            fontSize: 28,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Your progress on this word will be lost.',
          style: GoogleFonts.nunito(fontSize: 18, color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Stay',
              style: GoogleFonts.fredoka(fontSize: 22, color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Leave',
              style: GoogleFonts.fredoka(
                fontSize: 22,
                color: const Color(0xFFFFD600),
              ),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final gc = context.read<GameController>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          // Back button with confirmation dialog
          BouncyButton(
            onTap: () async {
              final leave = await _confirmLeave(context);
              if (leave && context.mounted) Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black26,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white38, width: 1.5),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const Spacer(),
          const StarCounter(),
          const Spacer(),
          // Mute toggle
          BouncyButton(
            onTap: gc.toggleMute,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black26,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white38, width: 1.5),
              ),
              child: Icon(
                isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slots row
// ─────────────────────────────────────────────────────────────────────────────

class _SlotsRow extends StatelessWidget {
  const _SlotsRow({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          state.slots.length,
          (i) => SpellingSlot(
            key: ValueKey('slot_$i'),
            index: i,
            letter: state.slots[i],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tile area
// ─────────────────────────────────────────────────────────────────────────────

class _TileArea extends StatelessWidget {
  const _TileArea({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: List.generate(state.tilePool.length, (i) {
            final letter = state.tilePool[i];
            final isHighlighted = state.highlightTileIndex == i;
            return _HighlightWrapper(
              highlighted: isHighlighted,
              child: LetterTile(
                key: ValueKey('tile_${i}_$letter'),
                letter: letter,
                index: i,
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Wraps a tile with a glowing highlight border when [highlighted] is true.
class _HighlightWrapper extends StatelessWidget {
  const _HighlightWrapper({required this.highlighted, required this.child});

  final bool highlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!highlighted) return child;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0xFFFFD600), blurRadius: 16, spreadRadius: 4),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hint button
// ─────────────────────────────────────────────────────────────────────────────

class _HintButton extends StatelessWidget {
  const _HintButton({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final gc = context.read<GameController>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: BouncyButton(
        onTap: gc.activateHint,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD600), Color(0xFFFF6D00)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: Colors.white,
                size: 26,
              ),
              const SizedBox(width: 8),
              Text(
                'Hint',
                style: GoogleFonts.fredoka(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
