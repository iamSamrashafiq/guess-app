import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../app_theme.dart';
import '../controllers/game_controller.dart';
import '../data/progress_store.dart';
import '../models/difficulty_level.dart';
import '../widgets/animated_background.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/star_counter.dart';
import 'gameplay_screen.dart';

/// Home screen — app title, star count, difficulty selector, play button.
/// Satisfies Requirements 13.1, 7.1, 7.4, 9.3, 10.5.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.read<ProgressStore>();
    final gc = context.watch<GameController>();
    final difficulty = gc.state.difficulty;
    final isMuted = gc.state.isMuted;
    final totalStars = gc.state.sessionStars;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBackground(),
          // Mute toggle — top-right
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: _MuteButton(isMuted: isMuted),
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                // App title with rainbow gradient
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
                    'Spell It!',
                    style: GoogleFonts.fredoka(
                      fontSize: 56,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black38),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Star counter (reads from ProgressStore for total)
                StarCounter(starCount: totalStars),
                const SizedBox(height: 40),
                // Difficulty selector
                _DifficultySelector(
                  selected: difficulty,
                  onSelect: (level) {
                    gc.setDifficulty(level);
                    store.setDifficulty(level);
                  },
                ),
                const SizedBox(height: 48),
                // Play button
                BouncyButton(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GameplayScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.hotPink, AppColors.purple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Text(
                      'PLAY ▶',
                      style: GoogleFonts.fredoka(
                        fontSize: 32,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Difficulty selector chips
// ─────────────────────────────────────────────────────────────────────────────

class _DifficultySelector extends StatelessWidget {
  const _DifficultySelector({required this.selected, required this.onSelect});

  final DifficultyLevel selected;
  final ValueChanged<DifficultyLevel> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: DifficultyLevel.values.map((level) {
        final isSelected = level == selected;
        return BouncyButton(
          onTap: () => onSelect(level),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [AppColors.electricBlue, AppColors.purple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected ? null : Colors.white24,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isSelected ? Colors.white : Colors.white54,
                width: isSelected ? 2.5 : 1.5,
              ),
              boxShadow: isSelected
                  ? const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              level.label,
              style: GoogleFonts.fredoka(
                fontSize: 20,
                color: Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mute toggle button
// ─────────────────────────────────────────────────────────────────────────────

class _MuteButton extends StatelessWidget {
  const _MuteButton({required this.isMuted});

  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final gc = context.read<GameController>();
    return BouncyButton(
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
    );
  }
}
