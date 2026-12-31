import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/constants.dart';
import '../providers/app_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/animated_character.dart';
import '../widgets/character_picker_sheet.dart';
import '../widgets/language_filter_bar.dart';
import '../widgets/rhyme_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final character = controller.activeCharacter;
    final songs = controller.filteredSongs;
    final heroAccent = colorFromHex(character.colorHex);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppConstants.appName,
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Stickers & Stars',
            onPressed: () => AppRoutes.openProgress(context, controller),
            icon: const Icon(Icons.emoji_events_rounded),
          ),
          IconButton(
            tooltip: 'Parent Settings',
            onPressed: () => AppRoutes.openSettingsWithGate(context, controller),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Interactive character stage
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  heroAccent.withValues(alpha: 0.22),
                  heroAccent.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: heroAccent.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                AnimatedCharacter(
                  character: character,
                  mood: controller.characterMood,
                  size: 108,
                  reducedMotion: controller.settings.reducedMotion,
                  onTap: controller.tapCharacter,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi! I\'m ${character.nameEn} (${character.nameTa})',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        character.greetingEn,
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        character.greetingTa,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => CharacterPickerSheet.show(
                              context: context,
                              characters: controller.characters,
                              selectedId: character.id,
                              reducedMotion: controller.settings.reducedMotion,
                              onSelect: (c) => controller.selectCharacter(c.id),
                            ),
                            icon: const Icon(Icons.pets_rounded, size: 18),
                            label: const Text('Friends'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LanguageFilterBar(
            selected: controller.activeFilter,
            onChanged: controller.setFilter,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nursery Rhymes (${songs.length})',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                '★ ${controller.totalStars}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.amber.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (songs.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.favorite_border_rounded, size: 40),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the heart on a rhyme to save it here!',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final song in songs) ...[
              RhymeCard(
                song: song,
                progress: controller.progressFor(song.id),
                showTransliteration: controller.settings.showTransliteration,
                onTap: () => controller.openSongInKaraoke(song),
                onToggleFavorite: () => controller.toggleFavorite(song.id),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
