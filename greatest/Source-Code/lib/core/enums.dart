enum RhymeLanguage {
  english('English'),
  tamil('தமிழ்');

  const RhymeLanguage(this.label);
  final String label;

  static RhymeLanguage fromString(String? value) {
    return switch (value?.toLowerCase()) {
      'tamil' || 'ta' => RhymeLanguage.tamil,
      _ => RhymeLanguage.english,
    };
  }
}

enum LanguageFilter {
  all('All'),
  english('English'),
  tamil('தமிழ்'),
  favorites('Saved');

  const LanguageFilter(this.label);
  final String label;

  static LanguageFilter fromString(String? value) {
    return LanguageFilter.values.firstWhere(
      (e) => e.name == value,
      orElse: () => LanguageFilter.all,
    );
  }
}

enum CharacterMood {
  idle,
  tapReact,
  dance,
  sing,
  cheer,
  sleepy,
}

enum InstrumentKind {
  melodic,
  percussion;

  static InstrumentKind fromString(String? value) {
    return value == 'percussion'
        ? InstrumentKind.percussion
        : InstrumentKind.melodic;
  }
}

enum GameType {
  beatTapParty('Beat Tap Party'),
  copyTheBeat('Copy the Beat');

  const GameType(this.label);
  final String label;

  static GameType fromString(String? value) {
    return value == 'copyTheBeat'
        ? GameType.copyTheBeat
        : GameType.beatTapParty;
  }
}

enum AppThemePreference {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemePreference(this.label);
  final String label;

  static AppThemePreference fromString(String? value) {
    return AppThemePreference.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppThemePreference.system,
    );
  }
}
