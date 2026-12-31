import 'package:material_ui/material_ui.dart';

import '../models/rhyme_song.dart';

class KaraokeLyricsView extends StatelessWidget {
  const KaraokeLyricsView({
    super.key,
    required this.song,
    required this.positionMs,
    required this.showTransliteration,
    required this.accentColor,
    required this.onLineTap,
  });

  final RhymeSong song;
  final int positionMs;
  final bool showTransliteration;
  final Color accentColor;
  final ValueChanged<LyricLine> onLineTap;

  @override
  Widget build(BuildContext context) {
    final activeIdx = song.activeLineIndexAt(positionMs);
    final theme = Theme.of(context);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: song.lyrics.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final line = song.lyrics[idx];
        final isActive = idx == activeIdx;
        final words = line.resolvedWords;

        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onLineTap(line),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isActive
                  ? accentColor.withValues(alpha: 0.16)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isActive ? accentColor : theme.colorScheme.outlineVariant,
                width: isActive ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final word in words)
                      _WordChip(
                        word: word,
                        isCurrentLine: isActive,
                        isHighlighted:
                            isActive && positionMs >= word.startMs && positionMs < word.endMs,
                        accentColor: accentColor,
                      ),
                  ],
                ),
                if (showTransliteration && line.textTranslit != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    line.textTranslit!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.word,
    required this.isCurrentLine,
    required this.isHighlighted,
    required this.accentColor,
  });

  final LyricWord word;
  final bool isCurrentLine;
  final bool isHighlighted;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      padding: EdgeInsets.symmetric(
        horizontal: isHighlighted ? 8 : 2,
        vertical: isHighlighted ? 2 : 0,
      ),
      decoration: BoxDecoration(
        color: isHighlighted ? accentColor : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        word.text,
        style: TextStyle(
          fontSize: isCurrentLine ? 21 : 17,
          fontWeight: isHighlighted
              ? FontWeight.w900
              : isCurrentLine
                  ? FontWeight.w800
                  : FontWeight.w600,
          color: isHighlighted
              ? Colors.white
              : isCurrentLine
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
