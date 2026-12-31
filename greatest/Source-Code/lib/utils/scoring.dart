/// Gentle toddler-friendly scoring: never awards 0 stars or a fail screen.
int calculateToddlerStars({required int beatsHit, required int totalBeats}) {
  if (totalBeats <= 0) return 1;
  final ratio = beatsHit / totalBeats;
  if (ratio >= 0.75) return 3;
  if (ratio >= 0.40) return 2;
  return 1;
}

String starPraiseMessage(int stars) {
  return switch (stars) {
    3 => 'Superstar Rhythm!',
    2 => 'Awesome Tapping!',
    _ => 'Yay! Great Try!',
  };
}
