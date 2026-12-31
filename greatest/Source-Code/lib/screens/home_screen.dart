import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/constants.dart';
import '../providers/app_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Large illustrated activity buttons
          Row(
            children: [
              Expanded(
                child: _IllustratedActivityButton(
                  title: 'Sing Along',
                  subtitle: 'Karaoke',
                  icon: Icons.mic_rounded,
                  color: AppColors.coral,
                  onTap: () => controller.selectTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _IllustratedActivityButton(
                  title: 'Play Instruments',
                  subtitle: '6 Sounds',
                  icon: Icons.piano_rounded,
                  color: AppColors.teal,
                  onTap: () => controller.selectTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _IllustratedActivityButton(
            title: 'Rhythm Games',
            subtitle: 'Beat Party & Copy Beat',
            icon: Icons.sports_esports_rounded,
            color: AppColors.berry,
            isWide: true,
            onTap: () => controller.selectTab(3),
          ),
          const SizedBox(height: 20),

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
                character: controller.characterById(song.characterId),
                reducedMotion: controller.settings.reducedMotion,
                onTap: () => controller.openSongInKaraoke(song),
                onToggleFavorite: () => controller.toggleFavorite(song.id),
              ),
              const SizedBox(height: 10),
            ],

          const SizedBox(height: 18),
          // Separate Parent Settings area
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: const Icon(Icons.lock_outline_rounded),
              ),
              title: const Text(
                'For Grown-ups',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text('Parent Settings · Theme, volume & reset'),
              trailing: FilledButton.tonal(
                onPressed: () => AppRoutes.openSettingsWithGate(context, controller),
                child: const Text('Open'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustratedActivityButton extends StatefulWidget {
  const _IllustratedActivityButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isWide = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isWide;

  @override
  State<_IllustratedActivityButton> createState() => _IllustratedActivityButtonState();
}

class _IllustratedActivityButtonState extends State<_IllustratedActivityButton> {
  bool _pressed = false;

  void _handleTap() {
    setState(() => _pressed = true);
    widget.onTap();
    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _pressed = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutBack,
      child: Material(
        color: widget.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          onTap: _handleTap,
          child: Container(
            constraints: BoxConstraints(minHeight: widget.isWide ? 84 : 112),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              border: Border.all(color: widget.color.withValues(alpha: 0.35), width: 1.5),
            ),
            child: widget.isWide
                ? Row(
                    children: [
                      _IconBadge(icon: widget.icon, color: widget.color),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              widget.subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_rounded, color: widget.color),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _IconBadge(icon: widget.icon, color: widget.color),
                      const SizedBox(height: 10),
                      Text(
                        widget.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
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

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}
