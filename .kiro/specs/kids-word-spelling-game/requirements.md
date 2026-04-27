# Requirements Document

## Introduction

A kids word spelling game built with Flutter + Flame where children aged 3–7 actively learn to spell words by viewing an animated GIF image and dragging letters into the correct slots to form the word. The game uses voice assistance, phonics feedback, a hint system, a star-based reward system, and a highly colorful, animated UI designed to delight young players. All words are available in a single flat pool with no categories or paywalls.

---

## Glossary

- **Game**: The kids word spelling Flutter application.
- **Player**: The child using the application (age 3–7).
- **Parent**: The adult who manages settings.
- **WordItem**: A data object containing a word, its associated GIF asset path, and a list of letter options (correct + distractors).
- **LetterTile**: A draggable UI widget representing a single letter.
- **SpellingSlot**: A drop target UI widget representing one character position in the target word.
- **Difficulty**: A game mode that controls the number of distractor letters and hint availability (Easy, Medium, Hard).
- **Distractor**: A letter tile that is not part of the correct word, used to increase spelling challenge.
- **Hint**: An in-game assistance action that highlights or auto-fills one letter.
- **Reward**: A star earned upon successfully completing a word.
- **VoiceEngine**: The text-to-speech and audio playback subsystem.
- **ProgressStore**: The local persistence layer that stores player progress and stars.
- **ConfettiEffect**: The animated particle celebration shown on correct word completion.
- **ShakeEffect**: The animation applied to the spelling slots when an incorrect word is submitted.

---

## Requirements

### Requirement 1: Word Presentation

**User Story:** As a Player, I want to see a large animated image of the word's subject, so that I understand what word I need to spell without being able to read yet.

#### Acceptance Criteria

1. WHEN a new round begins, THE Game SHALL display the WordItem's GIF image at a minimum size of 200×200 logical pixels in the center of the screen.
2. WHEN a new round begins, THE VoiceEngine SHALL play the prompt audio "What is this?" within 500ms of the image appearing.
3. WHEN the Player taps the displayed image, THE VoiceEngine SHALL play the pre-recorded MP3 pronunciation of the word within 300ms.
4. WHEN a new round begins, THE Game SHALL animate the image with a bounce-in entrance animation lasting no more than 600ms.

---

### Requirement 2: Letter Tile Generation

**User Story:** As a Player, I want to see a set of letter tiles I can choose from, so that I can pick the right letters to build the word.

#### Acceptance Criteria

1. WHEN a round begins in Easy difficulty, THE Game SHALL display only the letters contained in the target word (no Distractors), shuffled in random order.
2. WHEN a round begins in Medium difficulty, THE Game SHALL display the correct letters plus 2 Distractor letters, shuffled in random order.
3. WHEN a round begins in Hard difficulty, THE Game SHALL display the correct letters plus 4 Distractor letters, shuffled in random order.
4. THE Game SHALL ensure no duplicate LetterTile is shown beyond the count that letter appears in the target word, except for Distractors.
5. WHEN the Player taps a LetterTile, THE VoiceEngine SHALL speak the letter's phonetic sound via `flutter_tts` within 300ms.

---

### Requirement 3: Drag-and-Drop Spelling Interaction

**User Story:** As a Player, I want to drag letters into slots to build the word, so that I actively participate in spelling rather than passively watching.

#### Acceptance Criteria

1. THE Game SHALL render one SpellingSlot per character in the target word, displayed in a horizontal row.
2. WHEN the Player drags a LetterTile onto an empty SpellingSlot, THE Game SHALL place the letter in that slot and remove the tile from the available pool.
3. WHEN the Player drags a LetterTile onto an occupied SpellingSlot, THE Game SHALL reject the drop and return the dragged tile to its original position.
4. WHEN the Player taps a filled SpellingSlot, THE Game SHALL remove the letter from the slot and return it to the available letter pool.
5. WHILE all SpellingSlots are filled, THE Game SHALL automatically evaluate the spelled word without requiring an additional confirmation tap.
6. THE Game SHALL support touch drag interactions on both iOS and Android devices.

---

### Requirement 4: Correct Answer Feedback

**User Story:** As a Player, I want exciting feedback when I spell a word correctly, so that I feel rewarded and motivated to continue.

#### Acceptance Criteria

1. WHEN the Player completes a word correctly, THE Game SHALL display the ConfettiEffect animation for a minimum of 2 seconds.
2. WHEN the Player completes a word correctly, THE VoiceEngine SHALL play the pre-recorded congratulatory MP3 sound effect followed by the word spoken aloud via `flutter_tts` within 300ms of the correct evaluation.
3. WHEN the Player completes a word correctly, THE Game SHALL award 1 star to the Player's session score.
4. WHEN the Player completes a word correctly, THE Game SHALL advance to the next WordItem after the feedback animation completes.

---

### Requirement 5: Incorrect Answer Feedback

**User Story:** As a Player, I want gentle feedback when I spell a word incorrectly, so that I understand I made a mistake without feeling discouraged.

#### Acceptance Criteria

1. WHEN the Player submits an incorrect word, THE Game SHALL apply the ShakeEffect to the SpellingSlots row, lasting 400–600ms.
2. WHEN the Player submits an incorrect word, THE VoiceEngine SHALL play the pre-recorded try-again MP3 sound effect within 300ms.
3. WHEN the Player submits an incorrect word, THE Game SHALL clear all SpellingSlots and return all placed LetterTiles to the available pool.
4. THE Game SHALL NOT end the round or penalize the Player's star count for an incorrect attempt.

---

### Requirement 6: Hint System

**User Story:** As a Player, I want to ask for a hint when I'm stuck, so that I can make progress without becoming frustrated.

#### Acceptance Criteria

1. THE Game SHALL display a visible hint button on the gameplay screen.
2. WHEN the Player activates the hint and no SpellingSlot is filled, THE Game SHALL highlight the LetterTile corresponding to the first letter of the target word for 1500ms.
3. WHEN the Player activates the hint and at least one SpellingSlot is already filled, THE Game SHALL auto-fill the next empty SpellingSlot with the correct letter.
4. WHEN a hint auto-fills a SpellingSlot, THE Game SHALL remove the corresponding LetterTile from the available pool.
5. WHEN the Player activates the hint, THE Game SHALL NOT award a star for that round.

---

### Requirement 7: Difficulty Levels

**User Story:** As a Parent, I want to select a difficulty level appropriate for my child's age, so that the game is neither too easy nor too frustrating.

#### Acceptance Criteria

1. THE Game SHALL provide three selectable difficulty levels: Easy (recommended age 3–4), Medium (recommended age 5–6), and Hard (recommended age 6–7).
2. WHEN Easy difficulty is selected, THE Game SHALL limit word length to a maximum of 4 characters.
3. WHEN Hard difficulty is selected, THE Game SHALL hide the hint button by default.
4. THE Game SHALL persist the selected difficulty level in the ProgressStore across app sessions.
5. WHEN the Parent changes the difficulty level, THE Game SHALL apply the new difficulty starting from the next round.

---

### Requirement 8: Word Pool and Random Presentation

**User Story:** As a Player, I want to be presented with words in a random order from the full word pool, so that every session feels fresh and varied.

#### Acceptance Criteria

1. THE Game SHALL maintain a single flat pool of all WordItems with no category grouping.
2. WHEN a new round begins, THE Game SHALL select the next WordItem from the pool in a randomised order, ensuring no word repeats until all words in the pool have been shown.
3. WHEN all WordItems in the pool have been shown, THE Game SHALL reshuffle the pool and begin a new cycle.
4. THE Game SHALL make all WordItems in the pool available to the Player without any unlock requirement.
5. WHEN the Player launches the Game for the first time, THE Game SHALL begin gameplay immediately without requiring account creation or login.

---

### Requirement 9: Reward and Progress System

**User Story:** As a Player, I want to earn stars and celebrate milestones, so that I have a long-term goal to work toward.

#### Acceptance Criteria

1. THE ProgressStore SHALL persist the Player's total star count across app sessions using local device storage.
2. WHEN the Player earns a star, THE Game SHALL display an animated star icon filling in on the results screen.
3. THE Game SHALL display the Player's cumulative star count on the home screen.
4. WHEN the Player accumulates a milestone star count (multiples of 10), THE Game SHALL display an animated star-burst celebration overlay.
5. THE ProgressStore SHALL record which words the Player has successfully spelled at least once.

---

### Requirement 10: Voice Assistance and Phonics

**User Story:** As a Player, I want the app to speak letters and words to me, so that I learn correct pronunciation alongside spelling.

#### Acceptance Criteria

1. THE VoiceEngine SHALL use the `flutter_tts` package exclusively for letter phonics output.
2. THE VoiceEngine SHALL use pre-recorded MP3 files provided by the Developer for word pronunciations, congratulatory phrases, and prompt audio.
3. WHEN the VoiceEngine speaks a letter, THE VoiceEngine SHALL use the letter's phonetic sound (e.g., "ah" for A) rather than its alphabet name.
4. IF the `flutter_tts` engine fails to initialise on the current device, THEN THE VoiceEngine SHALL log the error and continue gameplay in a silent state without crashing.
5. THE Game SHALL provide a mute toggle that silences all VoiceEngine output and persists the mute state in the ProgressStore.

---

### Requirement 11: UI and Visual Design

**User Story:** As a Player, I want a visually exciting and colorful game, so that I am engaged and delighted throughout every session.

#### Acceptance Criteria

1. THE Game SHALL use a vibrant, high-saturation color palette with rainbow and gradient color schemes throughout all screens.
2. THE Game SHALL render LetterTiles with gradient fill colors that cycle through a rainbow palette, ensuring each tile is visually distinct.
3. WHEN the Player interacts with any tappable or draggable element, THE Game SHALL apply a bouncy scale animation (scale up then settle) lasting no more than 200ms.
4. THE Game SHALL display an animated background on the Gameplay Screen (e.g., slowly drifting stars, bubbles, or sparkles) that does not obscure gameplay elements.
5. WHEN the Player earns a star, THE Game SHALL display an animated star that scales up with a bounce effect before settling into the star counter.
6. THE Game SHALL use rounded, chunky typography sized at a minimum of 28sp for all gameplay text to ensure readability for young children.
7. THE Game SHALL apply consistent drop-shadow and glow effects to LetterTiles and SpellingSlots to give them a tactile, three-dimensional appearance.

---

### Requirement 12: Asset Requirements and Developer-Provided Content

**User Story:** As a Developer, I want a clear list of all assets required, so that I can source or create them before implementation begins.

#### Acceptance Criteria

1. THE Game SHALL use GIF format for all word images; each GIF SHALL be a minimum of 200×200px and provided by the Developer.
2. THE Game SHALL require the following pre-recorded MP3 audio assets at 44.1kHz, all provided by the Developer:
   - A correct-answer celebration sound: `assets/sounds/success.mp3`
   - An incorrect-answer prompt sound: `assets/sounds/fail.mp3`
   - One word pronunciation MP3 per WordItem (e.g., `assets/sounds/words/apple.mp3`)
   - One prompt audio file: `assets/sounds/what_is_this.mp3`
3. THE VoiceEngine SHALL use `flutter_tts` exclusively for letter phonics; no pre-recorded MP3 files are required for individual letter sounds.
4. THE Game SHALL use the `confetti` pub.dev package for the ConfettiEffect; no custom sprite sheet is required.
5. THE Game SHALL store GIF assets in `assets/gifs/` and audio assets in `assets/sounds/`.
6. THE Developer SHALL provide all GIF images and MP3 audio files before the implementation phase begins.

---

### Requirement 13: Navigation and Screen Structure

**User Story:** As a Player, I want clear navigation between the home screen and gameplay, so that I can find my way around the app easily.

#### Acceptance Criteria

1. THE Game SHALL provide a Home Screen displaying the app title, the Player's star count, a difficulty selector, and a "Play" button.
2. THE Game SHALL provide a Gameplay Screen that runs the full round loop (GIF image → letter tiles → drag → feedback).
3. THE Game SHALL provide a Results Screen shown after each round displaying the word, the Player's answer, stars earned, and a "Next Word" button.
4. WHEN the Player presses the device back button during gameplay, THE Game SHALL display a confirmation dialog before exiting the current round.

---

## Asset Checklist (Developer Action Required)

The following items must be sourced or created by the developer before implementation:

| Asset Type | Count | Format | Notes |
|---|---|---|---|
| Word images | 43 | GIF (animated) | One per WordItem — already present in `assets/gifs/` |
| SFX: correct answer | 1 | MP3 44.1kHz | `assets/sounds/success.mp3` — already provided |
| SFX: wrong answer / try again | 1 | MP3 44.1kHz | `assets/sounds/fail.mp3` — already provided |
| Word pronunciation audio | 43 | MP3 44.1kHz | One per WordItem, e.g. `assets/sounds/words/apple.mp3` |
| Prompt audio ("What is this?") | 1 | MP3 44.1kHz | `assets/sounds/what_is_this.mp3` |
| App icon | 1 | PNG 1024×1024px | Colorful, child-friendly |
| Splash screen image | 1 | PNG | Matches app icon style |

> Letter phonics (individual letter sounds) are handled at runtime by `flutter_tts` — no per-letter MP3s are required.

**Recommended free asset sources:**
- SFX & pronunciations: [Freesound.org](https://freesound.org)
- Word pronunciation reference: [Forvo](https://forvo.com)
