enum AudioTrackKind {
  melody,
  vocal,
  instrument,
  sfx;

  static AudioTrackKind fromString(String? value) {
    return AudioTrackKind.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AudioTrackKind.melody,
    );
  }
}

class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.assetPath,
    this.kind = AudioTrackKind.melody,
    this.durationMs,
    this.loopable = false,
  });

  final String id;
  final String assetPath;
  final AudioTrackKind kind;
  final int? durationMs;
  final bool loopable;

  Map<String, dynamic> toJson() => {
        'id': id,
        'assetPath': assetPath,
        'kind': kind.name,
        if (durationMs != null) 'durationMs': durationMs,
        'loopable': loopable,
      };

  factory AudioTrack.fromJson(Map<String, dynamic> json) => AudioTrack(
        id: json['id'] as String,
        assetPath: json['assetPath'] as String,
        kind: AudioTrackKind.fromString(json['kind'] as String?),
        durationMs: json['durationMs'] as int?,
        loopable: json['loopable'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AudioTrack &&
          other.id == id &&
          other.assetPath == assetPath &&
          other.kind == kind &&
          other.durationMs == durationMs &&
          other.loopable == loopable;

  @override
  int get hashCode => Object.hash(id, assetPath, kind, durationMs, loopable);
}
