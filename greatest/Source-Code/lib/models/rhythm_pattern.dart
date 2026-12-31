import 'rhyme_song.dart';

class RhythmPattern {
  const RhythmPattern({
    required this.id,
    required this.name,
    required this.bpm,
    this.beatsPerBar = 4,
    required this.cues,
  });

  final String id;
  final String name;
  final int bpm;
  final int beatsPerBar;
  final List<BeatCue> cues;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bpm': bpm,
        'beatsPerBar': beatsPerBar,
        'cues': cues.map((c) => c.toJson()).toList(),
      };

  factory RhythmPattern.fromJson(Map<String, dynamic> json) => RhythmPattern(
        id: json['id'] as String,
        name: json['name'] as String,
        bpm: json['bpm'] as int,
        beatsPerBar: json['beatsPerBar'] as int? ?? 4,
        cues: (json['cues'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(BeatCue.fromJson)
            .toList(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RhythmPattern &&
          other.id == id &&
          other.name == name &&
          other.bpm == bpm &&
          other.beatsPerBar == beatsPerBar &&
          other.cues.length == cues.length;

  @override
  int get hashCode => Object.hash(id, name, bpm, beatsPerBar, cues.length);
}
