# Implementation Plan: Kids Word Spelling Game

## Overview

Implement a Flutter drag-and-drop word spelling game for children aged 3–7. The plan follows a bottom-up order: project setup → data/models → services → state management → widgets → screens → wiring. Each task is independently implementable and builds on the previous.

## Tasks

- [x] 1. Project setup — pubspec.yaml and asset registration
  - Add `provider`, `flutter_tts`, `confetti`, `shared_preferences`, `google_fonts` to `pubspec.yaml` dependencies (no `audioplayers` needed)
  - Register asset directories: `assets/gifs/`, `assets/sounds/`
  - Create the `lib/` folder structure: `data/`, `models/`, `controllers/`, `services/`, `screens/`, `widgets/`
  - _Requirements: 12.1, 12.4, 12.5_

- [x] 2. Data models
  - [x] 2.1 Implement `DifficultyLevel` enum with extension
    - Create `lib/models/difficulty_level.dart`
    - Implement `distractorCount`, `maxWordLength`, `hintVisible`, `label` extension getters
    - _Requirements: 7.1, 7.2, 7.3, 2.1, 2.2, 2.3_

  - [x] 2.2 Implement `WordItem` data class
    - Create `lib/models/word_item.dart` with `word` and `gifAsset` fields only (no `audioAsset` — flutter_tts speaks the word directly)
    - _Requirements: 1.1, 3.1_

  - [x] 2.3 Implement `GameState` data class
    - Create `lib/models/game_state.dart` with all fields and `copyWith`
    - Fields: `currentWord`, `tilePool`, `slots`, `sessionStars`, `hintUsedThisRound`, `isCorrect`, `isIncorrect`, `highlightTileIndex`, `difficulty`, `isMuted`
    - _Requirements: 3.1, 4.3, 5.1, 6.5, 9.1_

- [x] 3. Word data and persistence
  - [x] 3.1 Implement `word_data.dart` static word list
    - Create `lib/data/word_data.dart` with `kAllWords` list of all 41 `WordItem` entries mapping GIF filenames to clean words (word + gifAsset only)
    - _Requirements: 8.1, 8.4_

  - [x] 3.2 Implement `ProgressStore`
    - Create `lib/data/progress_store.dart` wrapping `shared_preferences`
    - Implement `init()`, `totalStars` / `incrementStars()`, `difficulty` / `setDifficulty()`, `isMuted` / `setMuted()`, `wordsSpelled` / `markWordSpelled()`
    - Fall back to in-memory values if `shared_preferences` is unavailable
    - _Requirements: 7.4, 9.1, 9.5, 10.5_

  - [ ]* 3.3 Write unit tests for `ProgressStore`
    - Test read/write round-trip for stars, difficulty, muted state, and wordsSpelled
    - _Requirements: 9.1, 9.5, 7.4, 10.5_

- [x] 4. VoiceEngine service
  - [x] 4.1 Implement `VoiceEngine`
    - Create `lib/services/voice_engine.dart` using `flutter_tts` exclusively
    - Implement `init()`, `speakLetter(letter)` using `kPhonetics` map, `speakWord(word)` speaking the word naturally, `playPrompt()` speaking "What is this?", `playSuccess()` speaking "Great job!", `playFail()` speaking "Try again!", `dispose()`
    - On `flutter_tts` init failure: log error, set `_ttsAvailable = false`, continue silently
    - Respect `isMuted` flag on all output methods
    - No MP3 files, no `audioplayers` dependency
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 2.5, 1.2, 1.3_

  - [ ]* 4.2 Write unit tests for `VoiceEngine`
    - Test that mute flag suppresses all calls
    - Test that TTS failure sets silent mode without throwing
    - _Requirements: 10.4, 10.5_

- [x] 5. GameController
  - [x] 5.1 Implement `GameController` core — round lifecycle and tile pool
    - Create `lib/controllers/game_controller.dart` extending `ChangeNotifier`
    - Implement `init(store)`, `startNextRound()`, `_shuffleQueue()`, `_buildTilePool(word)`, `_pickDistractors(count, exclude)`
    - Filter `kAllWords` by `difficulty.maxWordLength` at queue build time
    - Re-shuffle queue when exhausted (Req 8.3)
    - _Requirements: 8.1, 8.2, 8.3, 2.1, 2.2, 2.3, 2.4, 7.2_

  - [x] 5.2 Implement `GameController` interactions — drop, tap, evaluate
    - Implement `onLetterDropped(slotIndex, letter)`, `onSlotTapped(slotIndex)`, `_evaluate()`
    - Auto-evaluate when all slots are filled (Req 3.5)
    - On correct: call `VoiceEngine.playSuccess()` + `speakWord()`, `ProgressStore.incrementStars()`, emit `isCorrect=true`, advance after 2.5 s
    - On incorrect: call `VoiceEngine.playFail()`, emit `isIncorrect=true`, clear slots after 600 ms
    - _Requirements: 3.2, 3.3, 3.4, 3.5, 4.1, 4.2, 4.3, 4.4, 5.1, 5.2, 5.3, 5.4_

  - [x] 5.3 Implement `GameController` hint and mute
    - Implement `activateHint()`: highlight first tile if no slots filled; auto-fill next empty slot otherwise; set `hintUsedThisRound = true`
    - Implement `toggleMute()` and `setDifficulty(level)`
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 7.5, 10.5_

  - [ ]* 5.4 Write unit tests for `GameController`
    - Test round lifecycle: correct answer increments stars, advances round
    - Test round lifecycle: incorrect answer clears slots, no star penalty
    - Test tile pool: for any word of length N at each difficulty, pool size equals N + distractorCount
    - Test tile pool: no distractor duplicates a letter already in the word (unless word contains it)
    - Test hint: `hintUsedThisRound` blocks star award; auto-fill places correct letter
    - Test queue cycling: after all words shown, queue reshuffles and repeats
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 4.3, 5.4, 6.5, 8.2, 8.3_

- [x] 6. Checkpoint — core logic complete
  - Ensure all non-optional unit tests pass. Ask the user if questions arise.

- [x] 7. Core gameplay widgets
  - [x] 7.1 Implement `LetterTile` widget
    - Create `lib/widgets/letter_tile.dart`
    - Use `Draggable<String>` with rainbow gradient `BoxDecoration` (index-based from `AppColors.tileGradients`), `borderRadius: 16`, `boxShadow` for depth
    - `onDragStarted` calls `VoiceEngine.speakLetter(letter)`
    - Apply `BouncyButton` scale animation on tap (scale 1.0→1.2→1.0, ≤200ms)
    - Use `GoogleFonts.fredokaOne`, 32sp, white
    - _Requirements: 2.5, 3.2, 11.2, 11.3, 11.6, 11.7_

  - [x] 7.2 Implement `SpellingSlot` widget
    - Create `lib/widgets/spelling_slot.dart`
    - Use `DragTarget<String>` rejecting drops when slot is occupied
    - Empty state: dashed border container; filled state: gradient fill with `AnimatedScale` 0.0→1.0, 200ms
    - Tapping a filled slot calls `GameController.onSlotTapped(index)`
    - Highlight border when `candidateData.isNotEmpty`
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 11.7_

  - [x] 7.3 Implement `GifDisplay` widget
    - Create `lib/widgets/gif_display.dart`
    - Render `Image.asset(gifAsset)` at minimum 200×200 logical pixels
    - Wrap in `ScaleTransition` with `ElasticOut` curve, 600ms bounce-in on new word
    - Wrap in `GestureDetector` calling `VoiceEngine.speakWord(word)` on tap (≤300ms)
    - _Requirements: 1.1, 1.3, 1.4_

  - [x] 7.4 Implement `BouncyButton` widget
    - Create `lib/widgets/bouncy_button.dart`
    - `GestureDetector` + `AnimationController` scale 1.0→1.2→1.0, ≤200ms on tap
    - Accepts `child` and `onTap` callback
    - _Requirements: 11.3_

- [x] 8. Animation and decoration widgets
  - [x] 8.1 Implement `AnimatedBackground` widget
    - Create `lib/widgets/animated_background.dart`
    - `CustomPainter` with 25 floating star/circle particles using `SingleTickerProviderStateMixin`
    - Each particle has random position, drift velocity, opacity; `Ticker` updates every frame
    - Background gradient cycles between two color pairs with `AnimationController` `repeat(reverse: true)`
    - `shouldRepaint` returns `true` only when particle state changes
    - _Requirements: 11.4_

  - [x] 8.2 Implement `ConfettiOverlay` widget
    - Create `lib/widgets/confetti_overlay.dart`
    - Use `confetti` package `ConfettiController` with 2.5 s burst
    - Activate when `GameState.isCorrect == true`; dispose controller in `dispose()`
    - _Requirements: 4.1, 12.4_

  - [x] 8.3 Implement `StarCounter` widget
    - Create `lib/widgets/star_counter.dart`
    - Display cumulative star count with `AnimatedSwitcher` + `AnimatedScale` bounce when count changes
    - Show star-burst celebration overlay when count is a multiple of 10 (milestone)
    - _Requirements: 9.2, 9.3, 9.4, 11.5_

- [x] 9. App theme
  - Implement `lib/app_theme.dart` with `AppColors` (hotPink, electricBlue, sunnyYellow, limeGreen, orange, purple, `tileGradients` list) and `AppTextStyles` (`headline`, `tile`, `body` using `GoogleFonts.fredokaOne` / `GoogleFonts.nunito`, minimum 28sp)
  - _Requirements: 11.1, 11.2, 11.6_

- [x] 10. Screens
  - [x] 10.1 Implement `HomeScreen`
    - Create `lib/screens/home_screen.dart`
    - Stack: `AnimatedBackground` + `SafeArea` column with app title (Fredoka One 48sp rainbow gradient), `StarCounter`, difficulty selector (3 `BouncyButton` chips), "PLAY ▶" `BouncyButton` navigating to `GameplayScreen`, mute toggle (top-right `Positioned`)
    - Read/write difficulty via `GameController.setDifficulty()` and `ProgressStore`
    - _Requirements: 13.1, 7.1, 7.4, 9.3, 10.5_

  - [x] 10.2 Implement `GameplayScreen`
    - Create `lib/screens/gameplay_screen.dart`
    - Stack: `AnimatedBackground`, `ConfettiOverlay` (active on `isCorrect`), `SafeArea` column
    - Column: back button row with `StarCounter` + mute toggle, `GifDisplay`, `SlotsRow` (horizontal `Row` of `SpellingSlot`s with shake animation), `TileArea` (`Wrap` of `LetterTile`s), `HintButton` (hidden when `difficulty == hard`)
    - Shake: `AnimatedBuilder` + `Transform.translate` with `TweenSequence` (0→10→-10→8→-8→0, 500ms); trigger when `state.isIncorrect` flips to `true`
    - Back button shows confirmation dialog before exiting round
    - Prompt audio plays within 500ms of new round start
    - _Requirements: 1.2, 3.1, 3.5, 3.6, 5.1, 6.1, 6.3, 13.2, 13.4_

  - [x] 10.3 Implement `ResultScreen`
    - Create `lib/screens/result_screen.dart`
    - Stack: `AnimatedBackground` + `SafeArea` column with `GifDisplay`, word text (large rainbow), `StarRow` (animated star fill), "Next Word ▶" `BouncyButton` calling `GameController.startNextRound()`, "Home 🏠" `BouncyButton` calling `Navigator.popUntil`
    - _Requirements: 13.3, 9.2_

- [x] 11. Wire up `main.dart`
  - Create `lib/main.dart` with `MultiProvider` providing `ProgressStore`, `VoiceEngine`, and `GameController`
  - Call `ProgressStore.init()`, `VoiceEngine.init()`, `GameController.init(store)` in `main()` before `runApp`
  - Set `MaterialApp` theme using `AppColors` and `AppTextStyles`, define named routes for `HomeScreen`, `GameplayScreen`, `ResultScreen`
  - _Requirements: 8.5, 13.1, 13.2, 13.3_

- [x] 12. Final checkpoint — full integration
  - Ensure all non-optional tests pass and the app compiles without errors. Ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for a faster MVP
- Each task references specific requirements for traceability
- The design document contains all pseudocode and implementation details needed during execution
- No MP3 files are required — `flutter_tts` handles all audio: letter phonics, word pronunciations, "What is this?", "Great job!", "Try again!"
- The only assets needed are the GIFs in `assets/gifs/` and the two SFX files in `assets/sounds/` (success.mp3, fail.mp3) — both already present
