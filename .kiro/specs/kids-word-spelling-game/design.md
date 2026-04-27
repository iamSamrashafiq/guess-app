# Design Document: Kids Word Spelling Game

## Overview

A Flutter-based drag-and-drop word spelling game for children aged 3–7. The player sees an animated GIF of a word's subject, then drags letter tiles into spelling slots to form the word. The app uses vibrant visuals, all audio via `flutter_tts` (letters, words, prompts, feedback phrases), confetti celebrations, and local progress persistence via `shared_preferences`. No backend, no login, no categories, no MP3 files — pure offline fun.

The architecture is intentionally simple: three screens, a single `GameController` using `ChangeNotifier` + `Provider`, and a flat word pool. Flutter's built-in `Draggable`/`DragTarget` widgets handle all drag-and-drop interactions.

---

## Architecture

### Folder Structure

```
lib/
├── main.dart                        # App entry, Provider setup, theme
├── app_theme.dart                   # Colors, text styles, gradients
│
├── data/
│   ├── word_data.dart               # Static word list (WordItem definitions)
│   └── progress_store.dart          # SharedPreferences read/write wrapper
│
├── models/
│   ├── word_item.dart               # WordItem data class
│   ├── game_state.dart              # GameState data class (immutable snapshot)
│   └── difficulty_level.dart        # DifficultyLevel enum
│
├── controllers/
│   └── game_controller.dart         # ChangeNotifier — all game logic
│
├── services/
│   └── voice_engine.dart            # flutter_tts + audioplayers facade
│
├── screens/
│   ├── home_screen.dart
│   ├── gameplay_screen.dart
│   └── result_screen.dart
│
└── widgets/
    ├── letter_tile.dart             # Draggable letter tile
    ├── spelling_slot.dart           # DragTarget spelling slot
    ├── gif_display.dart             # Animated GIF widget with bounce-in
    ├── animated_background.dart     # Floating sparkles/stars layer
    ├── confetti_overlay.dart        # Confetti celebration wrapper
    ├── star_counter.dart            # Animated star count display
    └── bouncy_button.dart           # Scale-animated tap wrapper
```

### Dependency Graph

```mermaid
graph TD
    main["main.dart\n(MultiProvider)"] --> GC["GameController"]
    main --> PS["ProgressStore"]
    main --> VE["VoiceEngine"]

    HS["HomeScreen"] --> GC
    HS --> PS

    GS["GameplayScreen"] --> GC
    GS --> VE
    GS --> LT["LetterTile (Draggable)"]
    GS --> SS["SpellingSlot (DragTarget)"]
    GS --> GD["GifDisplay"]
    GS --> AB["AnimatedBackground"]
    GS --> CO["ConfettiOverlay"]

    RS["ResultScreen"] --> GC
    RS --> PS

    GC --> PS
    GC --> VE
    GC --> WD["word_data.dart"]
```

---

## Package Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # State management
  provider: ^6.1.2

  # Audio — flutter_tts handles ALL speech and sound feedback
  flutter_tts: ^4.2.0

  # Celebration effect
  confetti: ^0.7.0

  # Persistence
  shared_preferences: ^2.3.2

  # Fonts
  google_fonts: ^6.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
```

> Flutter's `Image.asset()` renders animated GIFs natively — no additional GIF package needed.
> `audioplayers` is NOT used — `flutter_tts` handles all audio output including word pronunciations, prompts, and feedback phrases.

---

## Data Models

### DifficultyLevel

```dart
enum DifficultyLevel { easy, medium, hard }

extension DifficultyLevelX on DifficultyLevel {
  int get distractorCount => switch (this) {
    DifficultyLevel.easy   => 0,
    DifficultyLevel.medium => 2,
    DifficultyLevel.hard   => 4,
  };

  int get maxWordLength => switch (this) {
    DifficultyLevel.easy   => 4,
    DifficultyLevel.medium => 99,
    DifficultyLevel.hard   => 99,
  };

  bool get hintVisible => this != DifficultyLevel.hard;

  String get label => switch (this) {
    DifficultyLevel.easy   => 'Easy (Age 3–4)',
    DifficultyLevel.medium => 'Medium (Age 5–6)',
    DifficultyLevel.hard   => 'Hard (Age 6–7)',
  };
}
```

### WordItem

```dart
class WordItem {
  final String word;       // e.g. "apple"
  final String gifAsset;   // e.g. "assets/gifs/apple.gif"

  const WordItem({
    required this.word,
    required this.gifAsset,
  });
}
```

### GameState

```dart
// Immutable snapshot consumed by UI via Provider
class GameState {
  final WordItem currentWord;
  final List<String> tilePool;        // remaining draggable letters (with duplicates)
  final List<String?> slots;          // filled slots; null = empty
  final int sessionStars;
  final bool hintUsedThisRound;
  final bool isCorrect;               // true after successful evaluation
  final bool isIncorrect;             // true briefly after failed evaluation
  final int highlightTileIndex;       // -1 = none; used by hint highlight
  final DifficultyLevel difficulty;
  final bool isMuted;

  const GameState({...});

  GameState copyWith({...});
}
```

---

## Word Data File

`lib/data/word_data.dart` contains the complete static word list. GIF filenames map to clean words as follows:

```dart
const List<WordItem> kAllWords = [
  WordItem(word: 'apple',       gifAsset: 'assets/gifs/apple.gif'),
  WordItem(word: 'banana',      gifAsset: 'assets/gifs/banana.gif'),
  WordItem(word: 'basketball',  gifAsset: 'assets/gifs/basketball.gif'),
  WordItem(word: 'beagle',      gifAsset: 'assets/gifs/beagle.gif'),
  WordItem(word: 'berries',     gifAsset: 'assets/gifs/berries.gif'),
  WordItem(word: 'bird',        gifAsset: 'assets/gifs/bird.gif'),
  WordItem(word: 'bus',         gifAsset: 'assets/gifs/bus-journey.gif'),
  WordItem(word: 'camel',       gifAsset: 'assets/gifs/camel.gif'),
  WordItem(word: 'camera',      gifAsset: 'assets/gifs/camera.gif'),
  WordItem(word: 'cat',         gifAsset: 'assets/gifs/cat.gif'),
  WordItem(word: 'crayons',     gifAsset: 'assets/gifs/crayons.gif'),
  WordItem(word: 'cricket',     gifAsset: 'assets/gifs/cricket.gif'),
  WordItem(word: 'cycling',     gifAsset: 'assets/gifs/cycling.gif'),
  WordItem(word: 'doll',        gifAsset: 'assets/gifs/doll.gif'),
  WordItem(word: 'dolphin',     gifAsset: 'assets/gifs/dolphin.gif'),
  WordItem(word: 'dragonfruit', gifAsset: 'assets/gifs/dragonfruit.gif'),
  WordItem(word: 'duck',        gifAsset: 'assets/gifs/duck-toy.gif'),
  WordItem(word: 'eraser',      gifAsset: 'assets/gifs/eraser.gif'),
  WordItem(word: 'fish',        gifAsset: 'assets/gifs/fish.gif'),
  WordItem(word: 'fitness',     gifAsset: 'assets/gifs/fitness.gif'),
  WordItem(word: 'grapefruit',  gifAsset: 'assets/gifs/grapefruit.gif'),
  WordItem(word: 'icecream',    gifAsset: 'assets/gifs/ice-cream.gif'),
  WordItem(word: 'kite',        gifAsset: 'assets/gifs/kites.gif'),
  WordItem(word: 'kiwi',        gifAsset: 'assets/gifs/kiwi.gif'),
  WordItem(word: 'koala',       gifAsset: 'assets/gifs/koala.gif'),
  WordItem(word: 'lion',        gifAsset: 'assets/gifs/lion.gif'),
  WordItem(word: 'car',         gifAsset: 'assets/gifs/mini-car.gif'),
  WordItem(word: 'nut',         gifAsset: 'assets/gifs/nut.gif'),
  WordItem(word: 'pineapple',   gifAsset: 'assets/gifs/pineapple.gif'),
  WordItem(word: 'plane',       gifAsset: 'assets/gifs/plane.gif'),
  WordItem(word: 'scissors',    gifAsset: 'assets/gifs/scissors.gif'),
  WordItem(word: 'turtle',      gifAsset: 'assets/gifs/sea-turtle.gif'),
  WordItem(word: 'snake',       gifAsset: 'assets/gifs/snake.gif'),
  WordItem(word: 'squirrel',    gifAsset: 'assets/gifs/squirrel.gif'),
  WordItem(word: 'starfish',    gifAsset: 'assets/gifs/starfish.gif'),
  WordItem(word: 'tangyuan',    gifAsset: 'assets/gifs/tangyuan.gif'),
  WordItem(word: 'teddy',       gifAsset: 'assets/gifs/teddy-bear.gif'),
  WordItem(word: 'tiger',       gifAsset: 'assets/gifs/tiger.gif'),
  WordItem(word: 'fruit',       gifAsset: 'assets/gifs/tropical-fruit.gif'),
  WordItem(word: 'truck',       gifAsset: 'assets/gifs/truck.gif'),
  WordItem(word: 'watermelon',  gifAsset: 'assets/gifs/watermelon.gif'),
];
```

At startup, `GameController` filters `kAllWords` by `difficulty.maxWordLength`, then shuffles the filtered list into a play queue.

---

## GameController (State Management)

`GameController extends ChangeNotifier` is the single source of truth. It is provided at the root via `ChangeNotifierProvider` so all screens can `context.watch<GameController>()`.

### Sequence: Round Lifecycle

```mermaid
sequenceDiagram
    participant UI as GameplayScreen
    participant GC as GameController
    participant VE as VoiceEngine
    participant PS as ProgressStore

    UI->>GC: startNextRound()
    GC->>GC: pop next WordItem from queue
    GC->>GC: build tilePool (correct letters + distractors, shuffled)
    GC->>GC: emit GameState (new round)
    GC->>VE: playPrompt("what_is_this")
    UI->>UI: render GIF with bounce-in

    UI->>GC: onLetterDropped(slotIndex, letter)
    GC->>GC: place letter in slot
    GC->>GC: if all slots filled → evaluate()
    alt correct
        GC->>VE: playSuccess()
        GC->>VE: speakWord(word)
        GC->>PS: incrementStars()
        GC->>GC: emit isCorrect=true
        UI->>UI: show ConfettiOverlay
        GC->>GC: (after 2.5s) startNextRound()
    else incorrect
        GC->>VE: playFail()
        GC->>GC: emit isIncorrect=true
        GC->>GC: (after 600ms) clearSlots(), emit isIncorrect=false
    end
```

### Key Methods

```dart
class GameController extends ChangeNotifier {
  // Initialisation
  Future<void> init(ProgressStore store);

  // Round control
  void startNextRound();
  void setDifficulty(DifficultyLevel level);

  // Drag-and-drop actions
  void onLetterDropped(int slotIndex, String letter);
  void onSlotTapped(int slotIndex);       // returns letter to pool

  // Hint
  void activateHint();

  // Mute
  void toggleMute();

  // Internal
  void _evaluate();
  void _buildTilePool(WordItem word);
  void _shuffleQueue();
}
```

### Tile Pool Construction

```
PROCEDURE buildTilePool(word, difficulty)
  letters ← word.word.split('').toList()
  distractors ← pickDistractors(difficulty.distractorCount, exclude: letters)
  pool ← letters + distractors
  pool.shuffle(Random())
  RETURN pool
END PROCEDURE

PROCEDURE pickDistractors(count, exclude)
  alphabet ← 'abcdefghijklmnopqrstuvwxyz'.split('')
  candidates ← alphabet.where((c) => NOT exclude.contains(c))
  candidates.shuffle()
  RETURN candidates.take(count).toList()
END PROCEDURE
```

---

## VoiceEngine

`VoiceEngine` is a plain Dart class (not a `ChangeNotifier`) injected via `Provider.value`. It wraps `flutter_tts` exclusively — no `audioplayers`, no MP3 files.

```dart
class VoiceEngine {
  final FlutterTts _tts = FlutterTts();
  bool isMuted = false;
  bool _ttsAvailable = true;

  // Letter phonics — phonetic sound via flutter_tts
  Future<void> speakLetter(String letter);

  // Word pronunciation — flutter_tts speaks the word naturally
  Future<void> speakWord(String word);

  // Prompts and feedback — all via flutter_tts
  Future<void> playPrompt();    // speaks "What is this?"
  Future<void> playSuccess();   // speaks "Great job!"
  Future<void> playFail();      // speaks "Try again!"

  Future<void> init();
  void dispose();
}
```

### Phonetic Letter Map

`flutter_tts` speaks the phonetic sound, not the alphabet name. A lookup map is used:

```dart
const Map<String, String> kPhonetics = {
  'a': 'ah', 'b': 'buh', 'c': 'kuh', 'd': 'duh', 'e': 'eh',
  'f': 'fuh', 'g': 'guh', 'h': 'huh', 'i': 'ih', 'j': 'juh',
  'k': 'kuh', 'l': 'luh', 'm': 'muh', 'n': 'nuh', 'o': 'oh',
  'p': 'puh', 'q': 'kwuh', 'r': 'ruh', 's': 'suh', 't': 'tuh',
  'u': 'uh', 'v': 'vuh', 'w': 'wuh', 'x': 'ksuh', 'y': 'yuh',
  'z': 'zuh',
};
```

If `flutter_tts` fails to initialise, `VoiceEngine` sets `_ttsAvailable = false` and all `speakLetter` calls become no-ops. Gameplay continues unaffected.

---

## ProgressStore

Thin wrapper around `shared_preferences`. All keys are string constants.

```dart
class ProgressStore {
  static const _keyStars       = 'total_stars';
  static const _keyDifficulty  = 'difficulty';
  static const _keyMuted       = 'muted';
  static const _keyWordsSpelled = 'words_spelled'; // JSON list of word strings

  Future<void> init();

  int   get totalStars;
  Future<void> incrementStars();

  DifficultyLevel get difficulty;
  Future<void> setDifficulty(DifficultyLevel level);

  bool  get isMuted;
  Future<void> setMuted(bool value);

  Set<String> get wordsSpelled;
  Future<void> markWordSpelled(String word);
}
```

---

## Screen Designs

### HomeScreen

```
Stack
└── AnimatedBackground (sparkles)
└── SafeArea
    └── Column
        ├── Text("Spell It!") — Fredoka One, 48sp, rainbow gradient
        ├── StarCounter(totalStars)
        ├── DifficultySelector (3 BouncyButton chips)
        ├── BouncyButton("PLAY ▶") → Navigator.push(GameplayScreen)
        └── MuteToggle (icon button, top-right via Positioned)
```

### GameplayScreen

```
Stack
├── AnimatedBackground
├── ConfettiOverlay (active when isCorrect)
└── SafeArea
    └── Column
        ├── Row [BackButton, StarCounter, MuteToggle]
        ├── GifDisplay(currentWord.gifAsset)   ← GestureDetector → speakWord
        ├── Expanded(SlotsRow)
        │   └── Row [ SpellingSlot × word.length ]
        ├── Expanded(TileArea)
        │   └── Wrap [ LetterTile × tilePool.length ]
        └── HintButton (hidden on Hard)
```

Widget rebuild is driven by `context.watch<GameController>().state`.

### ResultScreen

```
Stack
├── AnimatedBackground
└── SafeArea
    └── Column
        ├── GifDisplay(word.gifAsset)
        ├── Text(word.word) — large, rainbow
        ├── StarRow (animated star fill)
        ├── BouncyButton("Next Word ▶") → GameController.startNextRound()
        └── BouncyButton("Home 🏠") → Navigator.popUntil(HomeScreen)
```

---

## Drag-and-Drop Implementation

Flutter's `Draggable<String>` and `DragTarget<String>` are used directly — no third-party package.

### LetterTile

```dart
Draggable<String>(
  data: letter,                          // the letter character
  feedback: _TileWidget(letter, scale: 1.15, shadow: true),
  childWhenDragging: _TileWidget(letter, opacity: 0.3),
  onDragStarted: () => voiceEngine.speakLetter(letter),
  child: _TileWidget(letter),
)
```

`_TileWidget` is a `Container` with:
- `BoxDecoration` with `gradient: LinearGradient` (rainbow tile color from index)
- `borderRadius: BorderRadius.circular(16)`
- `boxShadow` for 3D depth
- `GoogleFonts.fredokaOne` text, 32sp, white

### SpellingSlot

```dart
DragTarget<String>(
  onWillAcceptWithDetails: (details) => slot == null,   // reject if occupied
  onAcceptWithDetails: (details) =>
      gameController.onLetterDropped(index, details.data),
  builder: (context, candidateData, rejectedData) =>
      _SlotWidget(
        letter: slot,
        isHighlighted: candidateData.isNotEmpty,
      ),
)
```

`_SlotWidget` is a `Container` with dashed border when empty, filled gradient when occupied. Tapping a filled slot calls `gameController.onSlotTapped(index)`.

### Shake Animation (Incorrect)

`AnimationController` with a `TweenSequence` on the `SlotsRow`'s horizontal offset:

```dart
// offset sequence: 0 → 10 → -10 → 8 → -8 → 0  (500ms total)
final shakeAnim = TweenSequence([
  TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
  TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
  TweenSequenceItem(tween: Tween(begin: -10.0, end: 8.0), weight: 2),
  TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 2),
  TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 1),
]).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
```

`GameplayScreen` watches `state.isIncorrect` and triggers `controller.forward(from: 0)` when it flips to `true`.

---

## Animation Strategy

| Animation | Widget | Mechanism |
|---|---|---|
| GIF bounce-in | `GifDisplay` | `ScaleTransition` + `ElasticOut` curve, 600ms |
| Letter tile tap | `BouncyButton` | `GestureDetector` + `AnimationController` scale 1.0→1.2→1.0, 150ms |
| Slot fill | `SpellingSlot` | `AnimatedScale` from 0.0→1.0, 200ms |
| Shake on wrong | `SlotsRow` | `AnimatedBuilder` + `Transform.translate`, 500ms |
| Confetti | `ConfettiOverlay` | `confetti` package `ConfettiController`, 2.5s burst |
| Star earn | `StarCounter` | `AnimatedScale` bounce + `AnimatedSwitcher` |
| Floating sparkles | `AnimatedBackground` | `CustomPainter` + `Ticker`, 20–30 particles |
| Gradient background | `AnimatedBackground` | `AnimatedContainer` cycling through 3 gradient stops |

### AnimatedBackground

`AnimatedBackground` uses a `SingleTickerProviderStateMixin` and a `CustomPainter` to draw 25 small star/circle particles. Each particle has a random position, drift velocity, and opacity. The `Ticker` updates positions every frame. The background gradient slowly cycles between two color pairs using an `AnimationController` with `repeat(reverse: true)`.

---

## App Theme

```dart
// lib/app_theme.dart

class AppColors {
  static const hotPink     = Color(0xFFFF2D78);
  static const electricBlue = Color(0xFF2979FF);
  static const sunnyYellow = Color(0xFFFFD600);
  static const limeGreen   = Color(0xFF76FF03);
  static const orange      = Color(0xFFFF6D00);
  static const purple      = Color(0xFFD500F9);

  // Rainbow tile gradient — one per tile index (cycles)
  static const tileGradients = [
    [Color(0xFFFF2D78), Color(0xFFFF6D00)],  // pink→orange
    [Color(0xFFFF6D00), Color(0xFFFFD600)],  // orange→yellow
    [Color(0xFFFFD600), Color(0xFF76FF03)],  // yellow→lime
    [Color(0xFF76FF03), Color(0xFF00E5FF)],  // lime→cyan
    [Color(0xFF00E5FF), Color(0xFF2979FF)],  // cyan→blue
    [Color(0xFF2979FF), Color(0xFFD500F9)],  // blue→purple
    [Color(0xFFD500F9), Color(0xFFFF2D78)],  // purple→pink
  ];
}

class AppTextStyles {
  static TextStyle headline(double size) =>
      GoogleFonts.fredokaOne(fontSize: size, color: Colors.white,
          shadows: [Shadow(blurRadius: 4, color: Colors.black38)]);

  static TextStyle tile(double size) =>
      GoogleFonts.fredokaOne(fontSize: size, color: Colors.white,
          fontWeight: FontWeight.bold);

  static TextStyle body(double size) =>
      GoogleFonts.nunito(fontSize: size, color: Colors.white,
          fontWeight: FontWeight.w700);
}
```

---

## Error Handling

| Scenario | Handling |
|---|---|
| `flutter_tts` init failure | Log error, set `_ttsAvailable = false`, silent gameplay |
| GIF asset missing | Flutter renders broken image placeholder; game continues |
| `shared_preferences` unavailable | `ProgressStore` falls back to in-memory values for the session |
| Empty word queue | `GameController._shuffleQueue()` re-populates from `kAllWords` |

---

## Testing Strategy

### Unit Tests

- `GameController`: round lifecycle, tile pool construction, distractor count per difficulty, hint logic, star increment, word queue cycling
- `ProgressStore`: read/write round-trip for stars, difficulty, muted, wordsSpelled
- `VoiceEngine`: mute flag suppresses calls, TTS failure sets silent mode

### Widget Tests

- `LetterTile`: renders letter, triggers `speakLetter` on drag start
- `SpellingSlot`: accepts drop when empty, rejects when occupied
- `GameplayScreen`: all slots filled triggers evaluation

### Integration / Golden Tests

- Full round: correct answer → confetti visible, star count increments
- Full round: incorrect answer → shake animation fires, slots cleared

### Property-Based Testing

Using `package:test` with manual property checks (no dedicated PBT library required for this scope):
- For any word of length N, `buildTilePool` always returns exactly `N + distractorCount` tiles
- No distractor letter duplicates a letter already in the word (unless the word itself contains duplicates)
- After a full queue cycle, every word in the filtered pool has been presented exactly once

---

## Security and Performance Considerations

- All assets are bundled locally — no network calls, no data collection, COPPA-safe by design
- GIF rendering: Flutter decodes GIFs on the raster thread; large GIFs (>2MB) should be optimised before bundling to avoid jank
- `AudioPlayer` instances are reused (not recreated per sound) to avoid latency
- `AnimatedBackground` painter uses `shouldRepaint` returning `true` only when particle state changes to avoid unnecessary repaints
- `ConfettiController` is disposed in `dispose()` to prevent memory leaks

---

## pubspec.yaml Asset Registration

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/gifs/
    - assets/sounds/
```
