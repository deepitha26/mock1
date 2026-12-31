abstract final class AppConstants {
  static const String appName = 'RhymesAndRhythms';
  static const String appTagline = 'Playful Tamil & English Nursery Rhymes';

  // Touch target minimums for toddler ergonomics (dp)
  static const double minTouchTarget = 56.0;
  static const double minPadSize = 64.0;
  static const double cardRadius = 24.0;
  static const double pillRadius = 999.0;

  // Local storage keys (versioned for safe migrations)
  static const String storageKeySettings = 'rnr.v1.settings';
  static const String storageKeyProgress = 'rnr.v1.progress';
  static const String storageKeySessions = 'rnr.v1.sessions';
  static const String storageKeyInstruments = 'rnr.v1.instruments_played';

  // Limits
  static const int maxSavedSessions = 50;
  static const int beatHitWindowMs = 350;

  // Bundled asset paths
  static const String rhymesEnAsset = 'assets/data/rhymes_en.json';
  static const String rhymesTaAsset = 'assets/data/rhymes_ta.json';
  static const String charactersAsset = 'assets/data/characters.json';
  static const String instrumentsAsset = 'assets/data/instruments.json';

  static const String sfxTapPop = 'assets/audio/tap_pop.wav';
  static const String sfxStarDing = 'assets/audio/star_ding.wav';
  static const String sfxCheerChime = 'assets/audio/cheer_chime.wav';
}
