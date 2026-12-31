import 'package:audioplayers/audioplayers.dart';

import '../core/constants.dart';
import '../models/instrument.dart';

abstract interface class AudioService {
  Future<void> playAsset(String assetPath, {double volume = 1.0});
  Future<void> playInstrumentNote(InstrumentNote note, {double volume = 1.0});
  Future<void> playTapPop({double volume = 0.7});
  Future<void> playStarDing({double volume = 0.9});
  Future<void> playCheer({double volume = 0.9});
  Future<void> stopAll();
  Future<void> dispose();
}

/// Real offline audio playback using bundled WAV assets via `audioplayers`.
/// Uses zero network calls, zero accounts, and zero paid services.
class BundledAudioService implements AudioService {
  BundledAudioService({int poolSize = 4})
      : _players = List.generate(poolSize, (_) => AudioPlayer());

  final List<AudioPlayer> _players;
  int _cursor = 0;
  bool _disposed = false;

  AudioPlayer _nextPlayer() {
    final player = _players[_cursor];
    _cursor = (_cursor + 1) % _players.length;
    return player;
  }

  String _normalizeAsset(String path) {
    return path.startsWith('assets/') ? path.substring('assets/'.length) : path;
  }

  @override
  Future<void> playAsset(String assetPath, {double volume = 1.0}) async {
    if (_disposed) return;
    final clamped = volume.clamp(0.0, 1.0);
    if (clamped <= 0.001) return;
    try {
      final player = _nextPlayer();
      await player.stop();
      await player.setVolume(clamped);
      await player.play(AssetSource(_normalizeAsset(assetPath)));
    } catch (_) {
      // Gracefully ignore playback exceptions on headless or restricted audio contexts.
    }
  }

  @override
  Future<void> playInstrumentNote(InstrumentNote note, {double volume = 1.0}) {
    return playAsset(note.assetPath, volume: volume);
  }

  @override
  Future<void> playTapPop({double volume = 0.7}) {
    return playAsset(AppConstants.sfxTapPop, volume: volume);
  }

  @override
  Future<void> playStarDing({double volume = 0.9}) {
    return playAsset(AppConstants.sfxStarDing, volume: volume);
  }

  @override
  Future<void> playCheer({double volume = 0.9}) {
    return playAsset(AppConstants.sfxCheerChime, volume: volume);
  }

  @override
  Future<void> stopAll() async {
    if (_disposed) return;
    for (final player in _players) {
      try {
        await player.stop();
      } catch (_) {}
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final player in _players) {
      try {
        await player.dispose();
      } catch (_) {}
    }
  }
}

/// Deterministic test double for unit and widget tests.
class NoopAudioService implements AudioService {
  final List<String> playedAssets = [];
  int stopCount = 0;

  @override
  Future<void> playAsset(String assetPath, {double volume = 1.0}) async {
    playedAssets.add(assetPath);
  }

  @override
  Future<void> playInstrumentNote(InstrumentNote note, {double volume = 1.0}) async {
    playedAssets.add(note.assetPath);
  }

  @override
  Future<void> playTapPop({double volume = 0.7}) async {
    playedAssets.add(AppConstants.sfxTapPop);
  }

  @override
  Future<void> playStarDing({double volume = 0.9}) async {
    playedAssets.add(AppConstants.sfxStarDing);
  }

  @override
  Future<void> playCheer({double volume = 0.9}) async {
    playedAssets.add(AppConstants.sfxCheerChime);
  }

  @override
  Future<void> stopAll() async {
    stopCount++;
  }

  @override
  Future<void> dispose() async {}
}
