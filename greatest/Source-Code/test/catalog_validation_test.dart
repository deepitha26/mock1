import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:rhymes_and_rhythms/core/constants.dart';
import 'package:rhymes_and_rhythms/core/enums.dart';
import 'package:rhymes_and_rhythms/models/models.dart';
import 'package:rhymes_and_rhythms/utils/catalog_validator.dart';

List<T> _decodeJsonList<T>(String path, T Function(Map<String, dynamic>) fromJson) {
  final raw = File(path).readAsStringSync();
  return (jsonDecode(raw) as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .map(fromJson)
      .toList();
}

void main() {
  test('All bundled JSON catalogs and WAV asset references are valid', () {
    final songs = [
      ..._decodeJsonList(AppConstants.rhymesEnAsset, RhymeSong.fromJson),
      ..._decodeJsonList(AppConstants.rhymesTaAsset, RhymeSong.fromJson),
    ];
    final characters = _decodeJsonList(AppConstants.charactersAsset, CharacterCompanion.fromJson);
    final instruments = _decodeJsonList(AppConstants.instrumentsAsset, Instrument.fromJson);

    final result = CatalogValidator.validate(
      songs: songs,
      characters: characters,
      instruments: instruments,
      assetExists: (path) => File(path).existsSync(),
    );

    expect(result.errors, isEmpty, reason: result.errors.join('\n'));
    expect(result.isValid, isTrue);
  });

  test('AudioTrack and RhythmPattern serialize and restore cleanly', () {
    const track = AudioTrack(
      id: 'melody_1',
      assetPath: 'assets/audio/bell_1.wav',
      kind: AudioTrackKind.melody,
      durationMs: 500,
      loopable: true,
    );
    expect(AudioTrack.fromJson(track.toJson()), equals(track));

    const pattern = RhythmPattern(
      id: 'pat_1',
      name: 'Simple 4/4',
      bpm: 100,
      beatsPerBar: 4,
      cues: [
        BeatCue(timestampMs: 500, laneIndex: 0, instrumentId: 'drum', cueLabel: 'Boom'),
      ],
    );
    expect(RhythmPattern.fromJson(pattern.toJson()), equals(pattern));
  });

  test('CatalogValidator catches missing assets, overlaps, and bad timing', () {
    const badChar = CharacterCompanion(
      id: 'c1',
      nameEn: 'C1',
      nameTa: 'C1',
      speciesEn: 'Bird',
      speciesTa: 'Bird',
      colorHex: '#000000',
      accentHex: '#FFFFFF',
      favoriteInstrumentId: 'missing_inst',
      greetingEn: 'Hi',
      greetingTa: 'Hi',
      soundAsset: 'assets/audio/does_not_exist.wav',
    );
    const badSong = RhymeSong(
      id: 's1',
      language: RhymeLanguage.english,
      titleNative: 'Bad',
      bpm: 100,
      durationMs: 5000,
      themeColorHex: '#000000',
      characterId: 'unknown_char',
      isLullaby: false,
      lyrics: [
        LyricLine(startMs: 0, endMs: 3000, textNative: 'Line 1'),
        LyricLine(startMs: 2500, endMs: 6000, textNative: 'Line 2'),
      ],
      beatMap: [
        BeatCue(timestampMs: 5500, laneIndex: 0, instrumentId: 'missing_inst', cueLabel: 'Boom'),
      ],
    );

    final result = CatalogValidator.validate(
      songs: const [badSong],
      characters: const [badChar],
      instruments: const [],
      assetExists: (_) => false,
    );

    expect(result.isValid, isFalse);
    expect(result.errors.length, greaterThanOrEqualTo(5));
  });
}
