import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/constants.dart';
import '../core/enums.dart';
import '../models/character_companion.dart';
import '../models/rhyme_progress.dart';
import '../models/rhyme_song.dart';
import 'animated_character.dart';

class RhymeCard extends StatelessWidget {
  const RhymeCard({
    super.key,
    required this.song,
    required this.progress,
    required this.showTransliteration,
    required this.onTap,
    required this.onToggleFavorite,
    this.character,
    this.reducedMotion = false,
  });

  final RhymeSong song;
  final RhymeProgress progress;
  final bool showTransliteration;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final CharacterCompanion? character;
  final bool reducedMotion;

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
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: 0.28),
                      accent.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: character != null
                    ? Center(
                        child: AnimatedCharacter(
                          character: character!,
                          mood: CharacterMood.idle,
                          size: 56,
                          reducedMotion: reducedMotion,
                        ),
                      )
                    : Icon(
                        song.isLullaby ? Icons.bedtime_rounded : Icons.music_note_rounded,
                        color: accent,
                        size: 32,
                      ),
              ),
              const SizedBox(width: 12),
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
              IconButton(
                tooltip: progress.isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: onToggleFavorite,
                icon: Icon(
                  progress.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: progress.isFavorite ? const Color(0xFFEF4444) : null,
                  size: 24,
                ),
              ),
              const SizedBox(width: 4),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: onTap,
                child: const Icon(Icons.play_arrow_rounded, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
