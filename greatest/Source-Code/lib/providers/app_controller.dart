import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/audio_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.rhymeRepository,
    required this.characterRepository,
    required this.instrumentRepository,
    required this.progressRepository,
    required this.audioService,
  });

  final RhymeRepository rhymeRepository;
  final CharacterRepository characterRepository;
  final InstrumentRepository instrumentRepository;
  final ProgressRepository progressRepository;
  final AudioService audioService;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  List<RhymeSong> _songs = const [];
  List<CharacterCompanion> _characters = const [];
  List<Instrument> _instruments = const [];

  AppSettings _settings = const AppSettings();
  Map<String, RhymeProgress> _progress = {};
  List<GameSessionResult> _sessions = [];
  Set<String> _playedInstruments = {};

  LanguageFilter _activeFilter = LanguageFilter.all;
  String? _activeSongId;
  int _selectedTabIndex = 0;
  CharacterMood _characterMood = CharacterMood.idle;
  Timer? _moodResetTimer;

  List<RhymeSong> get songs => _songs;
  List<CharacterCompanion> get characters => _characters;
  List<Instrument> get instruments => _instruments;
  AppSettings get settings => _settings;
  Map<String, RhymeProgress> get progressMap => Map.unmodifiable(_progress);
  List<GameSessionResult> get sessions => List.unmodifiable(_sessions);
  Set<String> get playedInstruments => Set.unmodifiable(_playedInstruments);
  LanguageFilter get activeFilter => _activeFilter;
  int get selectedTabIndex => _selectedTabIndex;
  CharacterMood get characterMood => _characterMood;

  CharacterCompanion get activeCharacter {
    if (_characters.isEmpty) {
      return const CharacterCompanion(
        id: 'kavi',
        nameEn: 'Kavi',
        nameTa: 'கவி',
        speciesEn: 'Peacock',
        speciesTa: 'மயில்',
        colorHex: '#00B4A6',
        accentHex: '#FFB703',
        favoriteInstrumentId: 'xylophone',
        greetingEn: "Let's dance and sing together!",
        greetingTa: 'வாங்க, ஆடிப் பாடுவோம்!',
        soundAsset: 'assets/audio/xylo_g5.wav',
      );
    }
    return _characters.firstWhere(
      (c) => c.id == _settings.selectedCharacterId,
      orElse: () => _characters.first,
    );
  }

  RhymeSong? get activeSong {
    if (_songs.isEmpty) return null;
    if (_activeSongId == null) return _songs.first;
    return _songs.firstWhere(
      (s) => s.id == _activeSongId,
      orElse: () => _songs.first,
    );
  }

  List<RhymeSong> get filteredSongs {
    return switch (_activeFilter) {
      LanguageFilter.all => _songs,
      LanguageFilter.english =>
        _songs.where((s) => s.language == RhymeLanguage.english).toList(growable: false),
      LanguageFilter.tamil =>
        _songs.where((s) => s.language == RhymeLanguage.tamil).toList(growable: false),
      LanguageFilter.favorites => _songs
          .where((s) => (_progress[s.id]?.isFavorite ?? false))
          .toList(growable: false),
    };
  }

  int get totalStars {
    var sum = 0;
    for (final p in _progress.values) {
      sum += p.bestStars;
    }
    return sum;
  }

  int get totalPlays {
    var sum = 0;
    for (final p in _progress.values) {
      sum += p.playCount;
    }
    return sum;
  }

  int get favoritesCount => _progress.values.where((p) => p.isFavorite).length;

  RhymeProgress progressFor(String songId) =>
      _progress[songId] ?? RhymeProgress(songId: songId);

  CharacterCompanion characterById(String id) {
    if (_characters.isEmpty) return activeCharacter;
    return _characters.firstWhere((c) => c.id == id, orElse: () => _characters.first);
  }

  Future<void> initialize() async {
    final results = await Future.wait([
      rhymeRepository.loadAll(),
      characterRepository.loadAll(),
      instrumentRepository.loadAll(),
    ]);
    _songs = results[0] as List<RhymeSong>;
    _characters = results[1] as List<CharacterCompanion>;
    _instruments = results[2] as List<Instrument>;
    _settings = progressRepository.loadSettings();
    _activeFilter = _settings.defaultFilter;
    _progress = progressRepository.loadProgress();
    _sessions = progressRepository.loadSessions();
    _playedInstruments = progressRepository.loadPlayedInstruments();
    _activeSongId = _songs.isNotEmpty ? _songs.first.id : null;
    _isLoaded = true;
    notifyListeners();
  }

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setFilter(LanguageFilter filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void openSongInKaraoke(RhymeSong song) {
    _activeSongId = song.id;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void setActiveSong(RhymeSong song) {
    _activeSongId = song.id;
    notifyListeners();
  }

  void nextSong() {
    if (_songs.isEmpty) return;
    final currentIdx = _songs.indexWhere((s) => s.id == _activeSongId);
    final nextIdx = currentIdx < 0 ? 0 : (currentIdx + 1) % _songs.length;
    _activeSongId = _songs[nextIdx].id;
    notifyListeners();
  }

  void previousSong() {
    if (_songs.isEmpty) return;
    final currentIdx = _songs.indexWhere((s) => s.id == _activeSongId);
    final prevIdx = currentIdx <= 0 ? _songs.length - 1 : currentIdx - 1;
    _activeSongId = _songs[prevIdx].id;
    notifyListeners();
  }

  Future<void> selectCharacter(String characterId) async {
    _settings = _settings.copyWith(selectedCharacterId: characterId);
    notifyListeners();
    await progressRepository.saveSettings(_settings);
    await tapCharacter();
  }

  Future<void> tapCharacter({CharacterMood mood = CharacterMood.tapReact}) async {
    _setTemporaryMood(mood, const Duration(milliseconds: 1200));
    if (_settings.soundEnabled) {
      await audioService.playAsset(activeCharacter.soundAsset, volume: _settings.volume);
    }
  }

  void setCharacterMood(CharacterMood mood) {
    _moodResetTimer?.cancel();
    _characterMood = mood;
    notifyListeners();
  }

  void _setTemporaryMood(CharacterMood mood, Duration duration) {
    _moodResetTimer?.cancel();
    _characterMood = mood;
    notifyListeners();
    _moodResetTimer = Timer(duration, () {
      _characterMood = CharacterMood.idle;
      notifyListeners();
    });
  }

  Future<void> toggleFavorite(String songId) async {
    final current = progressFor(songId);
    _progress[songId] = current.copyWith(isFavorite: !current.isFavorite);
    notifyListeners();
    await progressRepository.saveProgress(_progress);
    if (_settings.soundEnabled) {
      await audioService.playTapPop(volume: _settings.volume * 0.7);
    }
  }

  Future<void> recordSongCompleted(String songId) async {
    final current = progressFor(songId);
    _progress[songId] = current.copyWith(
      playCount: current.playCount + 1,
      bestStars: current.bestStars < 1 ? 1 : current.bestStars,
      lastPlayedIso: DateTime.now().toIso8601String(),
    );
    _setTemporaryMood(CharacterMood.cheer, const Duration(milliseconds: 1800));
    notifyListeners();
    await progressRepository.saveProgress(_progress);
    if (_settings.soundEnabled) {
      await audioService.playCheer(volume: _settings.volume);
    }
  }

  Future<void> playInstrumentNote(String instrumentId, InstrumentNote note) async {
    _setTemporaryMood(CharacterMood.dance, const Duration(milliseconds: 900));
    if (!_playedInstruments.contains(instrumentId)) {
      _playedInstruments.add(instrumentId);
      notifyListeners();
      await progressRepository.savePlayedInstruments(_playedInstruments);
    }
    if (_settings.soundEnabled) {
      await audioService.playInstrumentNote(note, volume: _settings.volume);
    }
  }

  Future<void> recordGameSession(GameSessionResult result) async {
    _sessions.insert(0, result);
    if (_sessions.length > AppConstants.maxSavedSessions) {
      _sessions = _sessions.sublist(0, AppConstants.maxSavedSessions);
    }

    if (result.songId != null) {
      final current = progressFor(result.songId!);
      final newBestStars = result.starsEarned > current.bestStars
          ? result.starsEarned
          : current.bestStars;
      final newBestScore = result.beatsHit > current.bestScore
          ? result.beatsHit
          : current.bestScore;
      _progress[result.songId!] = current.copyWith(
        bestStars: newBestStars,
        bestScore: newBestScore,
        lastPlayedIso: result.playedAtIso,
      );
      await progressRepository.saveProgress(_progress);
    }

    _setTemporaryMood(CharacterMood.cheer, const Duration(milliseconds: 1800));
    notifyListeners();
    await progressRepository.saveSessions(_sessions);
    if (_settings.soundEnabled) {
      await audioService.playStarDing(volume: _settings.volume);
    }
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await progressRepository.saveSettings(_settings);
  }

  Future<void> resetProgressOnly() async {
    _progress = {};
    _sessions = [];
    _playedInstruments = {};
    await progressRepository.clearProgressOnly();
    notifyListeners();
  }

  @override
  void dispose() {
    _moodResetTimer?.cancel();
    audioService.dispose();
    super.dispose();
  }
}
