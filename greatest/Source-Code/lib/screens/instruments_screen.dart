import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../models/instrument.dart';
import '../providers/app_controller.dart';
import '../widgets/animated_character.dart';
import '../widgets/instrument_pad.dart';

class InstrumentsScreen extends StatefulWidget {
  const InstrumentsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<InstrumentsScreen> createState() => _InstrumentsScreenState();
}

class _InstrumentsScreenState extends State<InstrumentsScreen> {
  int _selectedIndex = 0;

  IconData _iconFor(String name) {
    return switch (name) {
      'album' => Icons.album_rounded,
      'graphic_eq' => Icons.graphic_eq_rounded,
      'notifications_active' => Icons.notifications_active_rounded,
      'blur_circular' => Icons.blur_circular_rounded,
      'piano' => Icons.piano_rounded,
      _ => Icons.music_note_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final instruments = widget.controller.instruments;
    if (instruments.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final safeIndex = _selectedIndex.clamp(0, instruments.length - 1);
    final current = instruments[safeIndex];
    final accent = colorFromHex(current.colorHex);
    final theme = Theme.of(context);
    final playedCount = widget.controller.playedInstruments.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Play Instruments', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                label: Text('$playedCount / ${instruments.length} tried'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Instrument selector strip
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < instruments.length; i++) ...[
                  _InstrumentChip(
                    instrument: instruments[i],
                    icon: _iconFor(instruments[i].iconName),
                    isSelected: i == safeIndex,
                    isTried: widget.controller.playedInstruments.contains(instruments[i].id),
                    onTap: () => setState(() => _selectedIndex = i),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  AnimatedCharacter(
                    character: widget.controller.activeCharacter,
                    mood: widget.controller.characterMood,
                    size: 88,
                    reducedMotion: widget.controller.settings.reducedMotion,
                    onTap: widget.controller.tapCharacter,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.nameEn,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                        ),
                        Text(
                          current.nameTa,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Tap the colorful pads to make music!'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: current.notes.length <= 2 ? 2 : (current.notes.length <= 4 ? 2 : 3),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              for (final note in current.notes)
                InstrumentPad(
                  note: note,
                  onTap: () => widget.controller.playInstrumentNote(current.id, note),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InstrumentChip extends StatelessWidget {
  const _InstrumentChip({
    required this.instrument,
    required this.icon,
    required this.isSelected,
    required this.isTried,
    required this.onTap,
  });

  final Instrument instrument;
  final IconData icon;
  final bool isSelected;
  final bool isTried;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(instrument.colorHex);
    return ChoiceChip(
      avatar: Icon(
        isTried ? Icons.check_circle_rounded : icon,
        size: 18,
        color: isSelected ? Colors.white : color,
      ),
      label: Text(instrument.nameEn),
      selected: isSelected,
      selectedColor: color,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontWeight: FontWeight.w800,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
