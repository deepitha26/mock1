/// Pure Dart playback clock for karaoke and rhythm games.
/// Supports pause, resume, seek, and toddler-friendly speeds (0.75x - 1.25x).
class RhythmClock {
  RhythmClock({required this.durationMs, double speed = 1.0})
      : _speed = speed.clamp(0.5, 2.0);

  final int durationMs;
  double _speed;
  int _positionMs = 0;
  bool _isPlaying = false;

  int get positionMs => _positionMs;
  bool get isPlaying => _isPlaying;
  double get speed => _speed;
  bool get isComplete => _positionMs >= durationMs;
  double get progress => durationMs <= 0 ? 0.0 : (_positionMs / durationMs).clamp(0.0, 1.0);

  void play() {
    if (isComplete) _positionMs = 0;
    _isPlaying = true;
  }

  void pause() {
    _isPlaying = false;
  }

  void reset() {
    _positionMs = 0;
    _isPlaying = false;
  }

  void seek(int targetMs) {
    _positionMs = targetMs.clamp(0, durationMs);
  }

  void setSpeed(double newSpeed) {
    _speed = newSpeed.clamp(0.5, 2.0);
  }

  /// Advances the clock by [deltaMs] scaled by [speed].
  /// Returns true when this tick crosses the end of the song.
  bool advance(int deltaMs) {
    if (!_isPlaying || deltaMs <= 0) return false;
    final prev = _positionMs;
    final next = (prev + (deltaMs * _speed).round()).clamp(0, durationMs);
    _positionMs = next;
    if (next >= durationMs) {
      _isPlaying = false;
      return prev < durationMs;
    }
    return false;
  }
}
