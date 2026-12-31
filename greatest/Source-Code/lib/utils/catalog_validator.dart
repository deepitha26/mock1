import '../models/models.dart';

typedef AssetExistsCheck = bool Function(String assetPath);

class CatalogValidationResult {
  const CatalogValidationResult({required this.errors});

  final List<String> errors;
  bool get isValid => errors.isEmpty;
}

/// Validates asset references, cross-model links, and timing metadata
/// across rhymes, characters, instruments, and rhythm patterns.
abstract final class CatalogValidator {
  static CatalogValidationResult validate({
    required List<RhymeSong> songs,
    required List<CharacterCompanion> characters,
    required List<Instrument> instruments,
    AssetExistsCheck? assetExists,
  }) {
    final errors = <String>[];
    final characterIds = characters.map((c) => c.id).toSet();
    final instrumentIds = instruments.map((i) => i.id).toSet();

    void checkAsset(String owner, String path) {
      if (path.trim().isEmpty || !path.startsWith('assets/')) {
        errors.add('$owner: invalid asset path "$path"');
        return;
      }
      if (assetExists != null && !assetExists(path)) {
        errors.add('$owner: missing bundled asset "$path"');
      }
    }

    for (final c in characters) {
      checkAsset('character:${c.id}', c.soundAsset);
      if (!instrumentIds.contains(c.favoriteInstrumentId)) {
        errors.add('character:${c.id}: unknown favoriteInstrumentId "${c.favoriteInstrumentId}"');
      }
    }

    for (final inst in instruments) {
      if (inst.notes.isEmpty) {
        errors.add('instrument:${inst.id}: must have at least 1 note');
      }
      for (final note in inst.notes) {
        checkAsset('instrument:${inst.id}/${note.id}', note.assetPath);
      }
    }

    for (final song in songs) {
      if (song.durationMs <= 0) {
        errors.add('song:${song.id}: durationMs must be > 0');
      }
      if (song.bpm <= 0) {
        errors.add('song:${song.id}: bpm must be > 0');
      }
      if (!characterIds.contains(song.characterId)) {
        errors.add('song:${song.id}: unknown characterId "${song.characterId}"');
      }
      if (song.lyrics.isEmpty) {
        errors.add('song:${song.id}: lyrics cannot be empty');
      }

      var prevEnd = 0;
      for (var i = 0; i < song.lyrics.length; i++) {
        final line = song.lyrics[i];
        if (line.startMs < 0 || line.startMs >= line.endMs || line.endMs > song.durationMs) {
          errors.add(
            'song:${song.id}: lyric[$i] timing (${line.startMs}..${line.endMs}) out of 0..${song.durationMs}',
          );
        }
        if (line.startMs < prevEnd) {
          errors.add('song:${song.id}: lyric[$i] overlaps previous line (start ${line.startMs} < $prevEnd)');
        }
        prevEnd = line.endMs;

        for (var w = 0; w < line.words.length; w++) {
          final word = line.words[w];
          if (word.startMs < line.startMs || word.startMs >= word.endMs || word.endMs > line.endMs) {
            errors.add('song:${song.id}: lyric[$i].word[$w] timing out of line bounds');
          }
        }
      }

      for (var b = 0; b < song.beatMap.length; b++) {
        final cue = song.beatMap[b];
        if (cue.timestampMs < 0 || cue.timestampMs > song.durationMs) {
          errors.add('song:${song.id}: beatMap[$b] timestamp ${cue.timestampMs} out of 0..${song.durationMs}');
        }
        if (cue.laneIndex < 0 || cue.laneIndex > 2) {
          errors.add('song:${song.id}: beatMap[$b] laneIndex ${cue.laneIndex} must be 0..2');
        }
        if (!instrumentIds.contains(cue.instrumentId)) {
          errors.add('song:${song.id}: beatMap[$b] unknown instrumentId "${cue.instrumentId}"');
        }
      }

      for (final asset in song.melodyAssets) {
        checkAsset('song:${song.id}/melody', asset);
      }
    }

    return CatalogValidationResult(errors: errors);
  }
}
