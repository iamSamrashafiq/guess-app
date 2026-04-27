import 'dart:developer' as developer;

import 'package:flutter_tts/flutter_tts.dart';

const Map<String, String> kPhonetics = {
  'a': 'ah',
  'b': 'buh',
  'c': 'kuh',
  'd': 'duh',
  'e': 'eh',
  'f': 'fuh',
  'g': 'guh',
  'h': 'huh',
  'i': 'ih',
  'j': 'juh',
  'k': 'kuh',
  'l': 'luh',
  'm': 'muh',
  'n': 'nuh',
  'o': 'oh',
  'p': 'puh',
  'q': 'kwuh',
  'r': 'ruh',
  's': 'suh',
  't': 'tuh',
  'u': 'uh',
  'v': 'vuh',
  'w': 'wuh',
  'x': 'ksuh',
  'y': 'yuh',
  'z': 'zuh',
};

class VoiceEngine {
  final FlutterTts _tts = FlutterTts();
  bool isMuted = false;
  bool _ttsAvailable = true;

  /// Initialises the TTS engine. On failure, logs the error and sets
  /// [_ttsAvailable] to false so all speak methods become no-ops.
  Future<void> init() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (e) {
      developer.log(
        'VoiceEngine: flutter_tts failed to initialise — $e',
        name: 'VoiceEngine',
        error: e,
      );
      _ttsAvailable = false;
    }
  }

  /// Speaks the phonetic sound for [letter] (e.g. "ah" for "a").
  Future<void> speakLetter(String letter) async {
    if (isMuted || !_ttsAvailable) return;
    final phonetic = kPhonetics[letter.toLowerCase()] ?? letter;
    await _tts.speak(phonetic);
  }

  /// Speaks [word] naturally via TTS.
  Future<void> speakWord(String word) async {
    if (isMuted || !_ttsAvailable) return;
    await _tts.speak(word);
  }

  /// Speaks the round prompt: "What is this?"
  Future<void> playPrompt() async {
    if (isMuted || !_ttsAvailable) return;
    await _tts.speak('What is this?');
  }

  /// Speaks the success phrase: "Great job!"
  Future<void> playSuccess() async {
    if (isMuted || !_ttsAvailable) return;
    await _tts.speak('Great job!');
  }

  /// Speaks the failure phrase: "Try again!"
  Future<void> playFail() async {
    if (isMuted || !_ttsAvailable) return;
    await _tts.speak('Try again!');
  }

  /// Releases TTS resources.
  void dispose() {
    _tts.stop();
  }
}
