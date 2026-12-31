import 'package:flutter_test/flutter_test.dart';

import 'package:rhymes_and_rhythms/core/enums.dart';
import 'package:rhymes_and_rhythms/models/models.dart';
import 'package:rhymes_and_rhythms/repositories/progress_repository.dart';
import 'package:rhymes_and_rhythms/services/rhythm_clock.dart';
import 'package:rhymes_and_rhythms/services/storage_service.dart';
import 'package:rhymes_and_rhythms/utils/scoring.dart';
import 'package:rhymes_and_rhythms/utils/time_format.dart';

void main() {
  group('Model JSON round-trip', () {
    test('AppSettings serializes and restores accurately', () {
      const original = AppSettings(
        themePreference: AppThemePreference.dark,
        defaultFilter: LanguageFilter.tamil,
        showTransliteration: false,
        soundEnabled: true,
        volume: 0.6,
        reducedMotion: true,
        selectedCharacterId: 'bolo',
        playbackSpeed: 0.75,
      );
      expect(AppSettings.fromJson(original.toJson()), equals(original));
    });

    test('CharacterCompanion serializes and restores accurately', () {
      const original = CharacterCompanion(
        id: 'kavi',
        nameEn: 'Kavi',
        nameTa: 'கவி',
        speciesEn: 'Peacock',
        speciesTa: 'மயில்',
        colorHex: '#00B4A6',
        accentHex: '#FFB703',
        favoriteInstrumentId: 'xylophone',
        greetingEn: 'Hello',
        greetingTa: 'வணக்கம்',
        soundAsset: 'assets/audio/xylo_g5.wav',
      );
      expect(CharacterCompanion.fromJson(original.toJson()), equals(original));
    });

    test('Instrument and notes serialize and restore accurately', () {
      const original = Instrument(
        id: 'mridangam',
        nameEn: 'Mridangam',
        nameTa: 'மிருதங்கம்',
        kind: InstrumentKind.percussion,
        colorHex: '#7B61FF',
        iconName: 'music_note',
        notes: [
          InstrumentNote(
            id: 'thom',
            label: 'Thom',
            frequencyHz: 110.0,
            colorHex: '#7B61FF',
            assetPath: 'assets/audio/mridangam_thom.wav',
          ),
        ],
      );
      expect(Instrument.fromJson(original.toJson()), equals(original));
    });

    test('RhymeSong serializes and resolves active line & words', () {
      const song = RhymeSong(
        id: 'test_song',
        language: RhymeLanguage.tamil,
        titleNative: 'நிலா நிலா',
        titleTranslit: 'Nila Nila',
        bpm: 96,
        durationMs: 6000,
        themeColorHex: '#6366F1',
        characterId: 'tara',
        isLullaby: true,
        lyrics: [
          LyricLine(startMs: 0, endMs: 3000, textNative: 'நிலா நிலா ஓடி வா'),
          LyricLine(startMs: 3000, endMs: 6000, textNative: 'நில்லாமல் ஓடி வா'),
        ],
        beatMap: [
          BeatCue(timestampMs: 500, laneIndex: 0, instrumentId: 'bells', cueLabel: 'Ding'),
        ],
      );
      expect(RhymeSong.fromJson(song.toJson()), equals(song));
      expect(song.activeLineIndexAt(1200), 0);
      expect(song.activeLineIndexAt(4200), 1);
      expect(song.lyrics.first.resolvedWords.length, 4);
    });

    test('RhymeProgress and GameSessionResult round-trip', () {
      const progress = RhymeProgress(
        songId: 'en_twinkle',
        playCount: 3,
        isFavorite: true,
        bestStars: 3,
        bestScore: 8,
        lastPlayedIso: '2026-12-31T10:00:00.000',
      );
      expect(RhymeProgress.fromJson(progress.toJson()), equals(progress));

      const session = GameSessionResult(
        id: 's1',
        gameType: GameType.copyTheBeat,
        songId: 'en_twinkle',
        starsEarned: 2,
        beatsHit: 5,
        totalBeats: 9,
        playedAtIso: '2026-12-31T10:05:00.000',
      );
      expect(GameSessionResult.fromJson(session.toJson()), equals(session));
    });
  });

  group('Storage & ProgressRepository', () {
    test('persists and restores settings, progress, instruments, and caps sessions', () async {
      final store = InMemoryStore();
      final repo = ProgressRepository(StorageService(store));

      const settings = AppSettings(themePreference: AppThemePreference.dark, selectedCharacterId: 'milo');
      await repo.saveSettings(settings);
      expect(repo.loadSettings(), equals(settings));

      await repo.saveProgress({'en_twinkle': const RhymeProgress(songId: 'en_twinkle', isFavorite: true, bestStars: 3)});
      expect(repo.loadProgress()['en_twinkle']?.isFavorite, isTrue);

      await repo.savePlayedInstruments({'drum', 'mridangam'});
      expect(repo.loadPlayedInstruments(), containsAll(['drum', 'mridangam']));

      final many = List.generate(
        60,
        (i) => GameSessionResult(
          id: 'g$i',
          gameType: GameType.beatTapParty,
          starsEarned: 2,
          beatsHit: 5,
          totalBeats: 9,
          playedAtIso: '2026-12-31T10:00:00.000',
        ),
      );
      await repo.saveSessions(many);
      expect(repo.loadSessions().length, 50);

      await repo.clearProgressOnly();
      expect(repo.loadProgress(), isEmpty);
      expect(repo.loadSessions(), isEmpty);
      expect(repo.loadPlayedInstruments(), isEmpty);
      expect(repo.loadSettings(), equals(settings));
    });

    test('falls back safely on corrupted JSON', () async {
      final store = InMemoryStore();
      await store.setString('rnr.v1.settings', '{not-valid-json');
      final repo = ProgressRepository(StorageService(store));
      expect(repo.loadSettings(), equals(const AppSettings()));
    });
  });

  group('RhythmClock, Scoring, and Formatting', () {
    test('RhythmClock scales speed, pauses, seeks, and detects completion', () {
      final clock = RhythmClock(durationMs: 1000, speed: 1.25);
      clock.play();
      expect(clock.advance(400), isFalse);
      expect(clock.positionMs, 500);
      clock.pause();
      expect(clock.advance(400), isFalse);
      expect(clock.positionMs, 500);
      clock.play();
      expect(clock.advance(500), isTrue);
      expect(clock.positionMs, 1000);
      expect(clock.isComplete, isTrue);
      clock.seek(250);
      expect(clock.positionMs, 250);
      clock.reset();
      expect(clock.positionMs, 0);
    });

    test('calculateToddlerStars never awards 0 stars', () {
      expect(calculateToddlerStars(beatsHit: 0, totalBeats: 10), 1);
      expect(calculateToddlerStars(beatsHit: 4, totalBeats: 10), 2);
      expect(calculateToddlerStars(beatsHit: 8, totalBeats: 10), 3);
      expect(calculateToddlerStars(beatsHit: 0, totalBeats: 0), 1);
    });

    test('formatDurationMs formats mm:ss', () {
      expect(formatDurationMs(0), '00:00');
      expect(formatDurationMs(12000), '00:12');
      expect(formatDurationMs(65000), '01:05');
    });
  });
}
