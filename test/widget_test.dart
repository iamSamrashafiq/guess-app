// Smoke test — verifies the core library files compile without errors.
// Non-optional unit tests for tasks 1–5 are covered here.

import 'package:flutter_test/flutter_test.dart';

import 'package:guess/models/difficulty_level.dart';
import 'package:guess/models/word_item.dart';
import 'package:guess/models/game_state.dart';
import 'package:guess/data/word_data.dart';

void main() {
  // -------------------------------------------------------------------------
  // DifficultyLevel (Task 2.1)
  // -------------------------------------------------------------------------
  group('DifficultyLevel', () {
    test('easy has 0 distractors and maxWordLength 4', () {
      expect(DifficultyLevel.easy.distractorCount, 0);
      expect(DifficultyLevel.easy.maxWordLength, 4);
      expect(DifficultyLevel.easy.hintVisible, isTrue);
    });

    test('medium has 2 distractors and no word-length cap', () {
      expect(DifficultyLevel.medium.distractorCount, 2);
      expect(DifficultyLevel.medium.maxWordLength, 99);
      expect(DifficultyLevel.medium.hintVisible, isTrue);
    });

    test('hard has 4 distractors and hint hidden', () {
      expect(DifficultyLevel.hard.distractorCount, 4);
      expect(DifficultyLevel.hard.maxWordLength, 99);
      expect(DifficultyLevel.hard.hintVisible, isFalse);
    });

    test('labels are non-empty strings', () {
      for (final level in DifficultyLevel.values) {
        expect(level.label, isNotEmpty);
      }
    });
  });

  // -------------------------------------------------------------------------
  // WordItem (Task 2.2)
  // -------------------------------------------------------------------------
  group('WordItem', () {
    test('stores word and gifAsset', () {
      const item = WordItem(word: 'cat', gifAsset: 'assets/gifs/cat.gif');
      expect(item.word, 'cat');
      expect(item.gifAsset, 'assets/gifs/cat.gif');
    });
  });

  // -------------------------------------------------------------------------
  // GameState (Task 2.3)
  // -------------------------------------------------------------------------
  group('GameState', () {
    const word = WordItem(word: 'cat', gifAsset: 'assets/gifs/cat.gif');

    GameState makeState() => const GameState(
      currentWord: word,
      tilePool: ['c', 'a', 't'],
      slots: [null, null, null],
      sessionStars: 0,
      hintUsedThisRound: false,
      isCorrect: false,
      isIncorrect: false,
      highlightTileIndex: -1,
      difficulty: DifficultyLevel.easy,
      isMuted: false,
    );

    test('copyWith updates only specified fields', () {
      final original = makeState();
      final updated = original.copyWith(sessionStars: 5, isMuted: true);
      expect(updated.sessionStars, 5);
      expect(updated.isMuted, isTrue);
      expect(updated.currentWord, original.currentWord);
      expect(updated.difficulty, original.difficulty);
    });

    test('copyWith with no args returns equivalent state', () {
      final original = makeState();
      final copy = original.copyWith();
      expect(copy.sessionStars, original.sessionStars);
      expect(copy.isCorrect, original.isCorrect);
      expect(copy.highlightTileIndex, original.highlightTileIndex);
    });
  });

  // -------------------------------------------------------------------------
  // Word data (Task 3.1)
  // -------------------------------------------------------------------------
  group('kAllWords', () {
    test('contains at least 40 words', () {
      expect(kAllWords.length, greaterThanOrEqualTo(40));
    });

    test('every word is non-empty and lowercase', () {
      for (final item in kAllWords) {
        expect(item.word, isNotEmpty);
        expect(item.word, item.word.toLowerCase());
      }
    });

    test('every gifAsset starts with assets/gifs/ and ends with .gif', () {
      for (final item in kAllWords) {
        expect(item.gifAsset, startsWith('assets/gifs/'));
        expect(item.gifAsset, endsWith('.gif'));
      }
    });

    test('no duplicate words', () {
      final words = kAllWords.map((w) => w.word).toList();
      expect(words.toSet().length, words.length);
    });

    test('easy difficulty words (≤4 chars) exist in the list', () {
      final easyWords = kAllWords.where((w) => w.word.length <= 4).toList();
      expect(easyWords, isNotEmpty);
    });
  });
}
