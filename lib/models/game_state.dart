import 'difficulty_level.dart';
import 'word_item.dart';

class GameState {
  final WordItem currentWord;
  final List<String> tilePool;
  final List<String?> slots;
  final int sessionStars;
  final bool hintUsedThisRound;
  final bool isCorrect;
  final bool isIncorrect;
  final int highlightTileIndex;
  final DifficultyLevel difficulty;
  final bool isMuted;

  const GameState({
    required this.currentWord,
    required this.tilePool,
    required this.slots,
    required this.sessionStars,
    required this.hintUsedThisRound,
    required this.isCorrect,
    required this.isIncorrect,
    required this.highlightTileIndex,
    required this.difficulty,
    required this.isMuted,
  });

  GameState copyWith({
    WordItem? currentWord,
    List<String>? tilePool,
    List<String?>? slots,
    int? sessionStars,
    bool? hintUsedThisRound,
    bool? isCorrect,
    bool? isIncorrect,
    int? highlightTileIndex,
    DifficultyLevel? difficulty,
    bool? isMuted,
  }) {
    return GameState(
      currentWord: currentWord ?? this.currentWord,
      tilePool: tilePool ?? this.tilePool,
      slots: slots ?? this.slots,
      sessionStars: sessionStars ?? this.sessionStars,
      hintUsedThisRound: hintUsedThisRound ?? this.hintUsedThisRound,
      isCorrect: isCorrect ?? this.isCorrect,
      isIncorrect: isIncorrect ?? this.isIncorrect,
      highlightTileIndex: highlightTileIndex ?? this.highlightTileIndex,
      difficulty: difficulty ?? this.difficulty,
      isMuted: isMuted ?? this.isMuted,
    );
  }
}
