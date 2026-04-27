enum DifficultyLevel { easy, medium, hard }

extension DifficultyLevelX on DifficultyLevel {
  int get distractorCount => switch (this) {
    DifficultyLevel.easy => 0,
    DifficultyLevel.medium => 2,
    DifficultyLevel.hard => 4,
  };

  int get maxWordLength => switch (this) {
    DifficultyLevel.easy => 4,
    DifficultyLevel.medium => 99,
    DifficultyLevel.hard => 99,
  };

  bool get hintVisible => this != DifficultyLevel.hard;

  String get label => switch (this) {
    DifficultyLevel.easy => 'Easy (Age 3–4)',
    DifficultyLevel.medium => 'Medium (Age 5–6)',
    DifficultyLevel.hard => 'Hard (Age 6–7)',
  };
}
