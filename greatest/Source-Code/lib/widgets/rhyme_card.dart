import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/constants.dart';
import '../models/rhyme_progress.dart';
import '../models/rhyme_song.dart';

class RhymeCard extends StatelessWidget {
  const RhymeCard({
    super.key,
    required this.song,
    required this.progress,
    required this.showTransliteration,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final RhymeSong song;
  final RhymeProgress progress;
  final bool showTransliteration;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final accent = colorFromHex(song.themeColorHex);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  song.isLullaby ? Icons.bedtime_rounded : Icons.music_note_rounded,
                  color: accent,
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AppConstants.pillRadius),
                          ),
                          child: Text(
                            song.language.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (progress.bestStars > 0)
                          Row(
                            children: List.generate(
                              3,
                              (idx) => Icon(
                                idx < progress.bestStars
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 16,
                                color: Colors.amber.shade700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      song.titleNative,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (showTransliteration && song.titleTranslit != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        song.titleTranslit!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(
                width: AppConstants.minTouchTarget,
                height: AppConstants.minTouchTarget,
                child: IconButton(
                  tooltip: progress.isFavorite ? 'Remove favorite' : 'Add favorite',
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    progress.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: progress.isFavorite ? const Color(0xFFEF4444) : null,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
