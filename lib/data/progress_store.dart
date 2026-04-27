import 'dart:convert';
import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

import '../models/difficulty_level.dart';

/// Thin wrapper around [SharedPreferences] for persisting player progress.
/// Falls back to in-memory values for the session if [SharedPreferences] is
/// unavailable (Requirements 7.4, 9.1, 9.5, 10.5).
class ProgressStore {
  static const _keyStars = 'total_stars';
  static const _keyDifficulty = 'difficulty';
  static const _keyMuted = 'muted';
  static const _keyWordsSpelled = 'words_spelled';

  SharedPreferences? _prefs;

  // In-memory state (used as fallback and as the live cache)
  int _stars = 0;
  DifficultyLevel _difficulty = DifficultyLevel.easy;
  bool _isMuted = false;
  Set<String> _wordsSpelled = {};

  /// Initialises the store. Must be called before accessing any values.
  /// If [SharedPreferences] throws, falls back to in-memory defaults.
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _stars = _prefs!.getInt(_keyStars) ?? 0;
      _difficulty =
          DifficultyLevel.values[(_prefs!.getInt(_keyDifficulty) ?? 0).clamp(
            0,
            DifficultyLevel.values.length - 1,
          )];
      _isMuted = _prefs!.getBool(_keyMuted) ?? false;

      final raw = _prefs!.getString(_keyWordsSpelled);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _wordsSpelled = decoded.cast<String>().toSet();
        }
      }
    } catch (e) {
      developer.log(
        'ProgressStore: SharedPreferences unavailable, using in-memory fallback. Error: $e',
        name: 'ProgressStore',
      );
      _prefs = null;
      // Reset to defaults
      _stars = 0;
      _difficulty = DifficultyLevel.easy;
      _isMuted = false;
      _wordsSpelled = {};
    }
  }

  // ---------------------------------------------------------------------------
  // Stars
  // ---------------------------------------------------------------------------

  int get totalStars => _stars;

  Future<void> incrementStars() async {
    _stars++;
    await _prefs?.setInt(_keyStars, _stars);
  }

  // ---------------------------------------------------------------------------
  // Difficulty
  // ---------------------------------------------------------------------------

  DifficultyLevel get difficulty => _difficulty;

  Future<void> setDifficulty(DifficultyLevel level) async {
    _difficulty = level;
    await _prefs?.setInt(_keyDifficulty, level.index);
  }

  // ---------------------------------------------------------------------------
  // Mute
  // ---------------------------------------------------------------------------

  bool get isMuted => _isMuted;

  Future<void> setMuted(bool value) async {
    _isMuted = value;
    await _prefs?.setBool(_keyMuted, value);
  }

  // ---------------------------------------------------------------------------
  // Words spelled
  // ---------------------------------------------------------------------------

  Set<String> get wordsSpelled => Set.unmodifiable(_wordsSpelled);

  Future<void> markWordSpelled(String word) async {
    if (_wordsSpelled.add(word)) {
      await _prefs?.setString(
        _keyWordsSpelled,
        jsonEncode(_wordsSpelled.toList()),
      );
    }
  }
}
