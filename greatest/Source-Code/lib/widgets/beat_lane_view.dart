import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/rhyme_song.dart';

class BeatLaneView extends StatelessWidget {
  const BeatLaneView({
    super.key,
    required this.beatMap,
    required this.positionMs,
    required this.hitIndices,
    required this.onLaneTap,
  });

  final List<BeatCue> beatMap;
  final int positionMs;
  final Set<int> hitIndices;
  final ValueChanged<int> onLaneTap;

  static const _laneColors = [
    Color(0xFFFF7052),
    Color(0xFF00B4A6),
    Color(0xFFFFB703),
  ];

  static const _laneLabels = ['Boom', 'Ding', 'Clap'];

  @override
  Widget build(BuildContext context) {
    final activeLane = <int, bool>{0: false, 1: false, 2: false};
    for (var i = 0; i < beatMap.length; i++) {
      if (hitIndices.contains(i)) continue;
      final cue = beatMap[i];
      if ((cue.timestampMs - positionMs).abs() <= AppConstants.beatHitWindowMs) {
        activeLane[cue.laneIndex] = true;
      }
    }

    return Row(
      children: [
        for (var lane = 0; lane < 3; lane++) ...[
          Expanded(
            child: _BeatPad(
              label: _laneLabels[lane],
              color: _laneColors[lane],
              isGlowing: activeLane[lane] ?? false,
              onTap: () => onLaneTap(lane),
            ),
          ),
          if (lane < 2) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _BeatPad extends StatelessWidget {
  const _BeatPad({
    required this.label,
    required this.color,
    required this.isGlowing,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isGlowing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isGlowing ? 1.07 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: Material(
        color: isGlowing ? color : color.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            height: 112,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isGlowing ? Colors.white : color,
                width: isGlowing ? 4 : 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isGlowing ? Icons.star_rounded : Icons.music_note_rounded,
                  color: Colors.white,
                  size: isGlowing ? 38 : 28,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
