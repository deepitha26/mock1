import '../core/enums.dart';

class GameSessionResult {
  const GameSessionResult({
    required this.id,
    required this.gameType,
    this.songId,
    required this.starsEarned,
    required this.beatsHit,
    required this.totalBeats,
    required this.playedAtIso,
  });

  final String id;
  final GameType gameType;
  final String? songId;
  final int starsEarned;
  final int beatsHit;
  final int totalBeats;
  final String playedAtIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'gameType': gameType.name,
        'songId': songId,
        'starsEarned': starsEarned,
        'beatsHit': beatsHit,
        'totalBeats': totalBeats,
        'playedAtIso': playedAtIso,
      };

  factory GameSessionResult.fromJson(Map<String, dynamic> json) => GameSessionResult(
        id: json['id'] as String,
        gameType: GameType.fromString(json['gameType'] as String?),
        songId: json['songId'] as String?,
        starsEarned: (json['starsEarned'] as int? ?? 1).clamp(1, 3),
        beatsHit: json['beatsHit'] as int? ?? 0,
        totalBeats: json['totalBeats'] as int? ?? 0,
        playedAtIso: json['playedAtIso'] as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameSessionResult &&
          other.id == id &&
          other.gameType == gameType &&
          other.songId == songId &&
          other.starsEarned == starsEarned &&
          other.beatsHit == beatsHit &&
          other.totalBeats == totalBeats &&
          other.playedAtIso == playedAtIso;

  @override
  int get hashCode =>
      Object.hash(id, gameType, songId, starsEarned, beatsHit, totalBeats, playedAtIso);
}
