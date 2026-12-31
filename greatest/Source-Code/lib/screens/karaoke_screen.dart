import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/constants.dart';
import '../core/enums.dart';
import '../models/rhyme_song.dart';
import '../providers/app_controller.dart';
import '../services/rhythm_clock.dart';
import '../utils/time_format.dart';
import '../widgets/animated_character.dart';
import '../widgets/karaoke_lyrics_view.dart';

class KaraokeScreen extends StatefulWidget {
  const KaraokeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<KaraokeScreen> createState() => _KaraokeScreenState();
}

class _KaraokeScreenState extends State<KaraokeScreen> {
  RhythmClock? _clock;
  Timer? _ticker;
  String? _loadedSongId;
  int _lastMelodyIndex = -1;

  @override
  void initState() {
    super.initState();
    _syncSong();
  }

  @override
  void didUpdateWidget(covariant KaraokeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSong();
  }

  void _syncSong() {
    final song = widget.controller.activeSong;
    if (song == null) return;
    if (_loadedSongId != song.id || _clock == null) {
      _ticker?.cancel();
      _loadedSongId = song.id;
      _lastMelodyIndex = -1;
      _clock = RhythmClock(
        durationMs: song.durationMs,
        speed: widget.controller.settings.playbackSpeed,
      );
    } else {
      _clock!.setSpeed(widget.controller.settings.playbackSpeed);
    }
  }

  void _togglePlay(RhymeSong song) {
    final clock = _clock;
    if (clock == null) return;
    if (clock.isPlaying) {
      clock.pause();
      _ticker?.cancel();
      widget.controller.setCharacterMood(CharacterMood.idle);
      setState(() {});
      return;
    }

    clock.play();
    widget.controller.setCharacterMood(CharacterMood.sing);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      final completed = clock.advance(50);
      _maybePlayMelodyNote(song, clock.positionMs);
      if (completed) {
        _ticker?.cancel();
        widget.controller.recordSongCompleted(song.id);
      }
      setState(() {});
    });
    setState(() {});
  }

  void _maybePlayMelodyNote(RhymeSong song, int posMs) {
    if (!widget.controller.settings.soundEnabled || song.melodyAssets.isEmpty) return;
    final stepMs = (song.durationMs / song.melodyAssets.length).round();
    if (stepMs <= 0) return;
    final idx = (posMs ~/ stepMs).clamp(0, song.melodyAssets.length - 1);
    if (idx != _lastMelodyIndex) {
      _lastMelodyIndex = idx;
      widget.controller.audioService.playAsset(
        song.melodyAssets[idx],
        volume: widget.controller.settings.volume * 0.65,
      );
    }
  }

  void _stop() {
    _ticker?.cancel();
    _lastMelodyIndex = -1;
    _clock?.reset();
    widget.controller.audioService.stopAll();
    widget.controller.setCharacterMood(CharacterMood.idle);
    setState(() {});
  }

  void _replay(RhymeSong song) {
    _ticker?.cancel();
    _lastMelodyIndex = -1;
    _clock?.reset();
    _togglePlay(song);
  }

  void _setSpeed(double speed) {
    widget.controller.updateSettings(
      widget.controller.settings.copyWith(playbackSpeed: speed),
    );
    _clock?.setSpeed(speed);
    setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _syncSong();
    final song = widget.controller.activeSong;
    if (song == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final clock = _clock!;
    final accent = colorFromHex(song.themeColorHex);
    final character = widget.controller.characterById(song.characterId);
    final progress = widget.controller.progressFor(song.id);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sing-Along', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          if (song.language == RhymeLanguage.tamil)
            IconButton(
              tooltip: 'Toggle transliteration',
              onPressed: () {
                widget.controller.updateSettings(
                  widget.controller.settings.copyWith(
                    showTransliteration: !widget.controller.settings.showTransliteration,
                  ),
                );
              },
              icon: Icon(
                widget.controller.settings.showTransliteration
                    ? Icons.subtitles_rounded
                    : Icons.subtitles_off_outlined,
              ),
            ),
          IconButton(
            tooltip: progress.isFavorite ? 'Remove favorite' : 'Add favorite',
            onPressed: () => widget.controller.toggleFavorite(song.id),
            icon: Icon(
              progress.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: progress.isFavorite ? const Color(0xFFEF4444) : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  AnimatedCharacter(
                    character: character,
                    mood: clock.isPlaying ? CharacterMood.sing : widget.controller.characterMood,
                    size: 92,
                    reducedMotion: widget.controller.settings.reducedMotion,
                    onTap: widget.controller.tapCharacter,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.titleNative,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        if (widget.controller.settings.showTransliteration &&
                            song.titleTranslit != null)
                          Text(
                            song.titleTranslit!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(height: 6),
                        Text(
                          '${song.language.label} · ${song.bpm} BPM · Sung ${progress.playCount}×',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Progress bar + controls
          Slider(
            value: clock.progress,
            activeColor: accent,
            onChanged: (value) {
              clock.seek((value * song.durationMs).round());
              _lastMelodyIndex = -1;
              setState(() {});
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDurationMs(clock.positionMs)),
                Text(formatDurationMs(song.durationMs)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: AppConstants.minTouchTarget,
                height: AppConstants.minTouchTarget,
                child: IconButton.filledTonal(
                  tooltip: 'Previous',
                  onPressed: () {
                    _stop();
                    widget.controller.previousSong();
                  },
                  icon: const Icon(Icons.skip_previous_rounded, size: 28),
                ),
              ),
              SizedBox(
                width: AppConstants.minTouchTarget,
                height: AppConstants.minTouchTarget,
                child: IconButton.filledTonal(
                  tooltip: 'Stop',
                  onPressed: _stop,
                  icon: const Icon(Icons.stop_rounded, size: 28),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                onPressed: () => _togglePlay(song),
                icon: Icon(clock.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 30),
                label: Text(clock.isPlaying ? 'Pause' : 'Play'),
              ),
              SizedBox(
                width: AppConstants.minTouchTarget,
                height: AppConstants.minTouchTarget,
                child: IconButton.filledTonal(
                  tooltip: 'Replay',
                  onPressed: () => _replay(song),
                  icon: const Icon(Icons.replay_rounded, size: 28),
                ),
              ),
              SizedBox(
                width: AppConstants.minTouchTarget,
                height: AppConstants.minTouchTarget,
                child: IconButton.filledTonal(
                  tooltip: 'Next',
                  onPressed: () {
                    _stop();
                    widget.controller.nextSong();
                  },
                  icon: const Icon(Icons.skip_next_rounded, size: 28),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Speed selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final speed in const [0.75, 1.0, 1.25]) ...[
                ChoiceChip(
                  label: Text('${speed}x'),
                  selected: (widget.controller.settings.playbackSpeed - speed).abs() < 0.01,
                  onSelected: (_) => _setSpeed(speed),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 18),
          KaraokeLyricsView(
            song: song,
            positionMs: clock.positionMs,
            showTransliteration: widget.controller.settings.showTransliteration,
            accentColor: accent,
            onLineTap: (line) {
              clock.seek(line.startMs);
              _lastMelodyIndex = -1;
              setState(() {});
            },
          ),
        ],
      ),
    );
  }
}
