import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/progress_store.dart';
import '../data/word_data.dart';
import '../models/difficulty_level.dart';
import '../models/game_state.dart';
import '../models/word_item.dart';
import '../services/voice_engine.dart';

class GameController extends ChangeNotifier {
  late ProgressStore _store;
  late VoiceEngine _voiceEngine;

  late GameState _state;
  GameState get state => _state;

  final List<WordItem> _queue = [];
  final _random = Random();

  // ---------------------------------------------------------------------------
  // Initialisation
  // ---------------------------------------------------------------------------

  Future<void> init(ProgressStore store, VoiceEngine voiceEngine) async {
    _store = store;
    _voiceEngine = voiceEngine;
    _shuffleQueue();
    startNextRound();
  }

  // ---------------------------------------------------------------------------
  // Round lifecycle
  // ---------------------------------------------------------------------------

  void startNextRound() {
    if (_queue.isEmpty) _shuffleQueue();

    final word = _queue.removeLast();
    final difficulty = _store.difficulty;

    _state = GameState(
      currentWord: word,
      tilePool: _buildTilePool(word, difficulty),
      slots: List.filled(word.word.length, null),
      sessionStars: _store.totalStars,
      hintUsedThisRound: false,
      isCorrect: false,
      isIncorrect: false,
      highlightTileIndex: -1,
      difficulty: difficulty,
      isMuted: _store.isMuted,
    );

    notifyListeners();
    _voiceEngine.playPrompt();
  }

  // ---------------------------------------------------------------------------
  // Queue management
  // ---------------------------------------------------------------------------

  void _shuffleQueue() {
    final difficulty = _store.difficulty;
    final filtered = kAllWords
        .where((w) => w.word.length <= difficulty.maxWordLength)
        .toList();
    filtered.shuffle(_random);
    _queue
      ..clear()
      ..addAll(filtered);
  }

  // ---------------------------------------------------------------------------
  // Tile pool construction
  // ---------------------------------------------------------------------------

  List<String> _buildTilePool(WordItem word, DifficultyLevel difficulty) {
    final letters = word.word.split('');
    final distractors = _pickDistractors(
      difficulty.distractorCount,
      exclude: letters,
    );
    final pool = [...letters, ...distractors];
    pool.shuffle(_random);
    return pool;
  }

  List<String> _pickDistractors(int count, {required List<String> exclude}) {
    if (count == 0) return [];
    final candidates = 'abcdefghijklmnopqrstuvwxyz'
        .split('')
        .where((c) => !exclude.contains(c))
        .toList();
    candidates.shuffle(_random);
    return candidates.take(count).toList();
  }

  // ---------------------------------------------------------------------------
  // Drag-and-drop interactions
  // ---------------------------------------------------------------------------

  void onLetterDropped(int slotIndex, String letter) {
    if (slotIndex < 0 || slotIndex >= _state.slots.length) return;
    if (_state.slots[slotIndex] != null) return;

    final newSlots = List<String?>.from(_state.slots);
    newSlots[slotIndex] = letter;

    final newPool = List<String>.from(_state.tilePool);
    newPool.remove(letter); // removes first occurrence

    _state = _state.copyWith(slots: newSlots, tilePool: newPool);
    notifyListeners();

    if (newSlots.every((s) => s != null)) {
      _evaluate();
    }
  }

  void onSlotTapped(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= _state.slots.length) return;
    final letter = _state.slots[slotIndex];
    if (letter == null) return;

    final newSlots = List<String?>.from(_state.slots);
    newSlots[slotIndex] = null;

    final newPool = List<String>.from(_state.tilePool)..add(letter);

    _state = _state.copyWith(slots: newSlots, tilePool: newPool);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Evaluation
  // ---------------------------------------------------------------------------

  void _evaluate() {
    final spelled = _state.slots.join();
    final target = _state.currentWord.word;

    if (spelled == target) {
      _voiceEngine.playSuccess();
      _voiceEngine.speakWord(target);
      if (!_state.hintUsedThisRound) {
        _store.incrementStars();
      }
      _state = _state.copyWith(
        isCorrect: true,
        sessionStars: _store.totalStars,
      );
      notifyListeners();

      Future.delayed(const Duration(milliseconds: 2500), startNextRound);
    } else {
      _voiceEngine.playFail();
      _state = _state.copyWith(isIncorrect: true);
      notifyListeners();

      Future.delayed(const Duration(milliseconds: 600), () {
        _state = _state.copyWith(
          slots: List.filled(_state.currentWord.word.length, null),
          tilePool: _buildTilePool(_state.currentWord, _state.difficulty),
          isIncorrect: false,
        );
        notifyListeners();
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Hint
  // ---------------------------------------------------------------------------

  void activateHint() {
    _state = _state.copyWith(hintUsedThisRound: true);

    final allEmpty = _state.slots.every((s) => s == null);

    if (allEmpty) {
      // Highlight the tile matching the first letter of the word
      final firstLetter = _state.currentWord.word[0];
      final tileIndex = _state.tilePool.indexOf(firstLetter);
      if (tileIndex != -1) {
        _state = _state.copyWith(highlightTileIndex: tileIndex);
        notifyListeners();
        Future.delayed(const Duration(milliseconds: 1500), () {
          _state = _state.copyWith(highlightTileIndex: -1);
          notifyListeners();
        });
      } else {
        notifyListeners();
      }
    } else {
      // Auto-fill the first empty slot with the correct letter
      final firstNullIndex = _state.slots.indexOf(null);
      if (firstNullIndex == -1) return;

      final correctLetter = _state.currentWord.word[firstNullIndex];

      final newSlots = List<String?>.from(_state.slots);
      newSlots[firstNullIndex] = correctLetter;

      final newPool = List<String>.from(_state.tilePool);
      newPool.remove(correctLetter);

      _state = _state.copyWith(slots: newSlots, tilePool: newPool);
      notifyListeners();

      if (newSlots.every((s) => s != null)) {
        _evaluate();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Mute
  // ---------------------------------------------------------------------------

  void toggleMute() {
    final current = _state.isMuted;
    _store.setMuted(!current);
    _voiceEngine.isMuted = !current;
    _state = _state.copyWith(isMuted: !current);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Difficulty
  // ---------------------------------------------------------------------------

  void setDifficulty(DifficultyLevel level) {
    _store.setDifficulty(level);
    _shuffleQueue();
    _state = _state.copyWith(difficulty: level);
    notifyListeners();
  }
}
