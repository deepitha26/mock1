import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/enums.dart';
import '../models/game_session.dart';
import '../models/rhyme_song.dart';
import '../providers/app_controller.dart';
import '../services/rhythm_clock.dart';
import '../utils/scoring.dart';
import '../widgets/animated_character.dart';
import '../widgets/beat_lane_view.dart';
import '../widgets/star_celebration.dart';

class RhythmGamesScreen extends StatefulWidget {
  const RhythmGamesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<RhythmGamesScreen> createState() => _RhythmGamesScreenState();
}

class _RhythmGamesScreenState extends State<RhythmGamesScreen> {
  GameType _activeGame = GameType.beatTapParty;

  // Beat Tap Party state
  RhythmClock? _clock;
  Timer? _ticker;
  final Set<int> _hitIndices = {};
  bool _beatFinished = false;
  int _beatStars = 1;

  // Copy the Beat state
  static const _echoColors = [
    Color(0xFFFF7052),
    Color(0xFF00B4A6),
    Color(0xFFFFB703),
    Color(0xFF7B61FF),
  ];
  static const _echoAssets = [
    'assets/audio/drum_boom.wav',
    'assets/audio/xylo_e5.wav',
    'assets/audio/bell_3.wav',
    'assets/audio/mridangam_nam.wav',
  ];
  static const _echoLabels = ['Boom', 'So', 'Chime', 'Nam'];

  final Random _rng = Random(42);
  List<int> _pattern = [];
  int _echoRound = 0;
  int _echoStep = 0;
  int _echoHits = 0;
  int _echoTotal = 0;
  int _litPad = -1;
  bool _isShowingPattern = false;
  bool _echoRunning = false;
  bool _echoFinished = false;
  int _echoStars = 1;

  void _startBeatParty(RhymeSong song) {
    _ticker?.cancel();
    _hitIndices.clear();
    _beatFinished = false;
    _clock = RhythmClock(durationMs: song.durationMs);
    _clock!.play();
    widget.controller.setCharacterMood(CharacterMood.dance);

    _ticker = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      final done = _clock!.advance(50);
      if (done) {
        _ticker?.cancel();
        _finishBeatParty(song);
      }
      setState(() {});
    });
    setState(() {});
  }

  void _tapBeatLane(RhymeSong song, int lane) {
    final clock = _clock;
    if (clock == null || !clock.isPlaying) return;
    final pos = clock.positionMs;
    int? matched;
    int bestDiff = AppConstants.beatHitWindowMs + 1;
    for (var i = 0; i < song.beatMap.length; i++) {
      if (_hitIndices.contains(i)) continue;
      final cue = song.beatMap[i];
      if (cue.laneIndex != lane) continue;
      final diff = (cue.timestampMs - pos).abs();
      if (diff <= AppConstants.beatHitWindowMs && diff < bestDiff) {
        bestDiff = diff;
        matched = i;
      }
    }
    if (matched != null) {
      _hitIndices.add(matched);
      if (widget.controller.settings.soundEnabled) {
        widget.controller.audioService.playStarDing(
          volume: widget.controller.settings.volume * 0.6,
        );
      }
    } else if (widget.controller.settings.soundEnabled) {
      widget.controller.audioService.playTapPop(
        volume: widget.controller.settings.volume * 0.5,
      );
    }
    setState(() {});
  }

  void _finishBeatParty(RhymeSong song) {
    final total = song.beatMap.length;
    final hit = _hitIndices.length;
    final stars = calculateToddlerStars(beatsHit: hit, totalBeats: total);
    _beatStars = stars;
    _beatFinished = true;
    widget.controller.recordGameSession(
      GameSessionResult(
        id: 'beat_${DateTime.now().millisecondsSinceEpoch}',
        gameType: GameType.beatTapParty,
        songId: song.id,
        starsEarned: stars,
        beatsHit: hit,
        totalBeats: total,
        playedAtIso: DateTime.now().toIso8601String(),
      ),
    );
  }

  Future<void> _startEchoGame() async {
    _echoRound = 1;
    _echoHits = 0;
    _echoTotal = 0;
    _echoRunning = true;
    _echoFinished = false;
    await _runEchoRound();
  }

  Future<void> _runEchoRound() async {
    final length = 2 + _echoRound; // 3, 4, 5 beats
    _pattern = List.generate(length, (_) => _rng.nextInt(4));
    _echoTotal += length;
    _echoStep = 0;
    await _playCurrentPattern();
  }

  Future<void> _playCurrentPattern() async {
    if (!mounted) return;
    setState(() {
      _isShowingPattern = true;
      _litPad = -1;
    });
    for (final pad in _pattern) {
      if (!mounted || !_echoRunning) return;
      setState(() => _litPad = pad);
      if (widget.controller.settings.soundEnabled) {
        await widget.controller.audioService.playAsset(
          _echoAssets[pad],
          volume: widget.controller.settings.volume,
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (!mounted || !_echoRunning) return;
      setState(() => _litPad = -1);
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (mounted) {
      setState(() => _isShowingPattern = false);
    }
  }

  Future<void> _tapEchoPad(int pad) async {
    if (!_echoRunning || _isShowingPattern || _echoFinished) return;
    setState(() => _litPad = pad);
    if (widget.controller.settings.soundEnabled) {
      await widget.controller.audioService.playAsset(
        _echoAssets[pad],
        volume: widget.controller.settings.volume,
      );
    }
    Future<void>.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _litPad = -1);
    });

    if (pad == _pattern[_echoStep]) {
      _echoHits++;
      _echoStep++;
      if (_echoStep >= _pattern.length) {
        if (_echoRound >= 3) {
          final stars = calculateToddlerStars(beatsHit: _echoHits, totalBeats: _echoTotal);
          setState(() {
            _echoStars = stars;
            _echoFinished = true;
            _echoRunning = false;
          });
          await widget.controller.recordGameSession(
            GameSessionResult(
              id: 'echo_${DateTime.now().millisecondsSinceEpoch}',
              gameType: GameType.copyTheBeat,
              starsEarned: stars,
              beatsHit: _echoHits,
              totalBeats: _echoTotal,
              playedAtIso: DateTime.now().toIso8601String(),
            ),
          );
        } else {
          _echoRound++;
          await Future<void>.delayed(const Duration(milliseconds: 450));
          await _runEchoRound();
        }
      }
    } else {
      // Gentle toddler-friendly replay instead of game-over
      _echoStep = 0;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await _playCurrentPattern();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _echoRunning = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.controller.activeSong;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rhythm Games', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          SegmentedButton<GameType>(
            segments: const [
              ButtonSegment(
                value: GameType.beatTapParty,
                icon: Icon(Icons.music_note_rounded),
                label: Text('Beat Party'),
              ),
              ButtonSegment(
                value: GameType.copyTheBeat,
                icon: Icon(Icons.hearing_rounded),
                label: Text('Copy Beat'),
              ),
            ],
            selected: {_activeGame},
            onSelectionChanged: (set) {
              _ticker?.cancel();
              _echoRunning = false;
              setState(() => _activeGame = set.first);
            },
          ),
          const SizedBox(height: 16),
          if (_activeGame == GameType.beatTapParty && song != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    AnimatedCharacter(
                      character: widget.controller.activeCharacter,
                      mood: widget.controller.characterMood,
                      size: 80,
                      reducedMotion: widget.controller.settings.reducedMotion,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.titleNative,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text('Hits: ${_hitIndices.length} / ${song.beatMap.length}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_beatFinished)
              StarCelebration(
                stars: _beatStars,
                scoreText: 'You tapped ${_hitIndices.length} of ${song.beatMap.length} beats!',
                onPlayAgain: () => _startBeatParty(song),
              )
            else ...[
              LinearProgressIndicator(value: _clock?.progress ?? 0.0, minHeight: 10),
              const SizedBox(height: 18),
              BeatLaneView(
                beatMap: song.beatMap,
                positionMs: _clock?.positionMs ?? -999,
                hitIndices: _hitIndices,
                onLaneTap: (lane) => _tapBeatLane(song, lane),
              ),
              const SizedBox(height: 20),
              Center(
                child: FilledButton.icon(
                  onPressed: (_clock?.isPlaying ?? false) ? null : () => _startBeatParty(song),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text((_clock?.isPlaying ?? false) ? 'Tap Glowing Pads!' : 'Start Beat Party'),
                ),
              ),
            ],
          ] else ...[
            if (_echoFinished)
              StarCelebration(
                stars: _echoStars,
                scoreText: 'You matched $_echoHits of $_echoTotal beats!',
                onPlayAgain: _startEchoGame,
              )
            else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        _echoRunning
                            ? (_isShowingPattern
                                ? 'Listen carefully! (Round $_echoRound of 3)'
                                : 'Your turn! Tap $_echoStep / ${_pattern.length}')
                            : 'Watch the pads light up, then copy the beat!',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  for (var i = 0; i < 4; i++)
                    AnimatedScale(
                      scale: _litPad == i ? 0.94 : 1.0,
                      duration: const Duration(milliseconds: 110),
                      child: Material(
                        color: _litPad == i
                            ? _echoColors[i]
                            : _echoColors[i].withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(24),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => _tapEchoPad(i),
                          child: Center(
                            child: Text(
                              _echoLabels[i],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (!_echoRunning)
                Center(
                  child: FilledButton.icon(
                    onPressed: _startEchoGame,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Copy Beat'),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
