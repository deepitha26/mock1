import '../core/enums.dart';

class LyricWord {
  const LyricWord({
    required this.startMs,
    required this.endMs,
    required this.text,
  });

  final int startMs;
  final int endMs;
  final String text;

  Map<String, dynamic> toJson() => {
        'startMs': startMs,
        'endMs': endMs,
        'text': text,
      };

  factory LyricWord.fromJson(Map<String, dynamic> json) => LyricWord(
        startMs: json['startMs'] as int,
        endMs: json['endMs'] as int,
        text: json['text'] as String,
      );
}

class LyricLine {
  const LyricLine({
    required this.startMs,
    required this.endMs,
    required this.textNative,
    this.textTranslit,
    this.words = const [],
  });

  final int startMs;
  final int endMs;
  final String textNative;
  final String? textTranslit;
  final List<LyricWord> words;

  /// Returns evenly distributed word timings if explicit word cues are omitted.
  List<LyricWord> get resolvedWords {
    if (words.isNotEmpty) return words;
    final parts = textNative.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (parts.isEmpty) return const [];
    final span = (endMs - startMs).clamp(1, 600000);
    final step = span / parts.length;
    return [
      for (var i = 0; i < parts.length; i++)
        LyricWord(
          startMs: (startMs + i * step).round(),
          endMs: (startMs + (i + 1) * step).round(),
          text: parts[i],
        ),
    ];
  }

  Map<String, dynamic> toJson() => {
        'startMs': startMs,
        'endMs': endMs,
        'textNative': textNative,
        'textTranslit': textTranslit,
        if (words.isNotEmpty) 'words': words.map((w) => w.toJson()).toList(),
      };

  factory LyricLine.fromJson(Map<String, dynamic> json) {
    final rawWords = (json['words'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(LyricWord.fromJson)
        .toList();
    return LyricLine(
      startMs: json['startMs'] as int,
      endMs: json['endMs'] as int,
      textNative: json['textNative'] as String,
      textTranslit: json['textTranslit'] as String?,
      words: rawWords,
    );
  }
}

class BeatCue {
  const BeatCue({
    required this.timestampMs,
    required this.laneIndex,
    required this.instrumentId,
    required this.cueLabel,
  });

  final int timestampMs;
  final int laneIndex;
  final String instrumentId;
  final String cueLabel;

  Map<String, dynamic> toJson() => {
        'timestampMs': timestampMs,
        'laneIndex': laneIndex,
        'instrumentId': instrumentId,
        'cueLabel': cueLabel,
      };

  factory BeatCue.fromJson(Map<String, dynamic> json) => BeatCue(
        timestampMs: json['timestampMs'] as int,
        laneIndex: (json['laneIndex'] as int).clamp(0, 2),
        instrumentId: json['instrumentId'] as String,
        cueLabel: json['cueLabel'] as String,
      );
}

class RhymeSong {
  const RhymeSong({
    required this.id,
    required this.language,
    required this.titleNative,
    this.titleTranslit,
    required this.bpm,
    required this.durationMs,
    required this.themeColorHex,
    required this.characterId,
    required this.isLullaby,
    required this.lyrics,
    required this.beatMap,
    this.melodyAssets = const [],
  });

  final String id;
  final RhymeLanguage language;
  final String titleNative;
  final String? titleTranslit;
  final int bpm;
  final int durationMs;
  final String themeColorHex;
  final String characterId;
  final bool isLullaby;
  final List<LyricLine> lyrics;
  final List<BeatCue> beatMap;
  final List<String> melodyAssets;

  int activeLineIndexAt(int positionMs) {
    if (lyrics.isEmpty) return -1;
    for (var i = 0; i < lyrics.length; i++) {
      final line = lyrics[i];
      if (positionMs >= line.startMs && positionMs < line.endMs) {
        return i;
      }
    }
    return positionMs >= lyrics.last.endMs ? lyrics.length - 1 : 0;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'language': language.name,
        'titleNative': titleNative,
        'titleTranslit': titleTranslit,
        'bpm': bpm,
        'durationMs': durationMs,
        'themeColorHex': themeColorHex,
        'characterId': characterId,
        'isLullaby': isLullaby,
        'lyrics': lyrics.map((l) => l.toJson()).toList(),
        'beatMap': beatMap.map((b) => b.toJson()).toList(),
        'melodyAssets': melodyAssets,
      };

  factory RhymeSong.fromJson(Map<String, dynamic> json) {
    return RhymeSong(
      id: json['id'] as String,
      language: RhymeLanguage.fromString(json['language'] as String?),
      titleNative: json['titleNative'] as String,
      titleTranslit: json['titleTranslit'] as String?,
      bpm: json['bpm'] as int,
      durationMs: json['durationMs'] as int,
      themeColorHex: json['themeColorHex'] as String,
      characterId: json['characterId'] as String,
      isLullaby: json['isLullaby'] as bool? ?? false,
      lyrics: (json['lyrics'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(LyricLine.fromJson)
          .toList(),
      beatMap: (json['beatMap'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(BeatCue.fromJson)
          .toList(),
      melodyAssets: (json['melodyAssets'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RhymeSong &&
          other.id == id &&
          other.language == language &&
          other.titleNative == titleNative &&
          other.bpm == bpm &&
          other.durationMs == durationMs &&
          other.lyrics.length == lyrics.length &&
          other.beatMap.length == beatMap.length;

  @override
  int get hashCode =>
      Object.hash(id, language, titleNative, bpm, durationMs, lyrics.length, beatMap.length);
}
