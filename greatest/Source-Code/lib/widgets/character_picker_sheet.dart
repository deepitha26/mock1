import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/enums.dart';
import '../models/character_companion.dart';
import 'animated_character.dart';

class CharacterPickerSheet extends StatelessWidget {
  const CharacterPickerSheet({
    super.key,
    required this.characters,
    required this.selectedId,
    required this.reducedMotion,
    required this.onSelect,
  });

  final List<CharacterCompanion> characters;
  final String selectedId;
  final bool reducedMotion;
  final ValueChanged<CharacterCompanion> onSelect;

  static Future<void> show({
    required BuildContext context,
    required List<CharacterCompanion> characters,
    required String selectedId,
    required bool reducedMotion,
    required ValueChanged<CharacterCompanion> onSelect,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => CharacterPickerSheet(
        characters: characters,
        selectedId: selectedId,
        reducedMotion: reducedMotion,
        onSelect: (c) {
          onSelect(c);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Your Musical Friend',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: [
                for (final character in characters)
                  _CharacterTile(
                    character: character,
                    isSelected: character.id == selectedId,
                    reducedMotion: reducedMotion,
                    onTap: () => onSelect(character),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterTile extends StatelessWidget {
  const _CharacterTile({
    required this.character,
    required this.isSelected,
    required this.reducedMotion,
    required this.onTap,
  });

  final CharacterCompanion character;
  final bool isSelected;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(character.colorHex);
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.16) : null,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? color : Theme.of(context).colorScheme.outlineVariant,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedCharacter(
              character: character,
              mood: isSelected ? CharacterMood.cheer : CharacterMood.idle,
              size: 72,
              reducedMotion: reducedMotion,
            ),
            const SizedBox(height: 4),
            Text(
              '${character.nameEn} · ${character.nameTa}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            Text(
              character.speciesEn,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
