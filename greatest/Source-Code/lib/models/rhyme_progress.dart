class RhymeProgress {
  const RhymeProgress({
    required this.songId,
    this.playCount = 0,
    this.isFavorite = false,
    this.bestStars = 0,
    this.bestScore = 0,
    this.lastPlayedIso,
  });

  final String songId;
  final int playCount;
  final bool isFavorite;
  final int bestStars;
  final int bestScore;
  final String? lastPlayedIso;

  RhymeProgress copyWith({
    int? playCount,
    bool? isFavorite,
    int? bestStars,
    int? bestScore,
    String? lastPlayedIso,
  }) {
    return RhymeProgress(
      songId: songId,
      playCount: playCount ?? this.playCount,
      isFavorite: isFavorite ?? this.isFavorite,
      bestStars: (bestStars ?? this.bestStars).clamp(0, 3),
      bestScore: bestScore ?? this.bestScore,
      lastPlayedIso: lastPlayedIso ?? this.lastPlayedIso,
    );
  }

  Map<String, dynamic> toJson() => {
        'songId': songId,
        'playCount': playCount,
        'isFavorite': isFavorite,
        'bestStars': bestStars,
        'bestScore': bestScore,
        'lastPlayedIso': lastPlayedIso,
      };

  factory RhymeProgress.fromJson(Map<String, dynamic> json) => RhymeProgress(
        songId: json['songId'] as String,
        playCount: json['playCount'] as int? ?? 0,
        isFavorite: json['isFavorite'] as bool? ?? false,
        bestStars: (json['bestStars'] as int? ?? 0).clamp(0, 3),
        bestScore: json['bestScore'] as int? ?? 0,
        lastPlayedIso: json['lastPlayedIso'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RhymeProgress &&
          other.songId == songId &&
          other.playCount == playCount &&
          other.isFavorite == isFavorite &&
          other.bestStars == bestStars &&
          other.bestScore == bestScore &&
          other.lastPlayedIso == lastPlayedIso;

  @override
  int get hashCode =>
      Object.hash(songId, playCount, isFavorite, bestStars, bestScore, lastPlayedIso);
}
