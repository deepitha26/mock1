import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../providers/app_controller.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stickers & Stars', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.star_rounded,
                      color: Colors.amber.shade700,
                      label: 'Stars',
                      value: '${controller.totalStars}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.music_note_rounded,
                      color: const Color(0xFFFF7052),
                      label: 'Songs Sung',
                      value: '${controller.totalPlays}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.favorite_rounded,
                      color: const Color(0xFFEF4444),
                      label: 'Saved',
                      value: '${controller.favoritesCount}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Instrument Stickers (${controller.playedInstruments.length} / ${controller.instruments.length})',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final inst in controller.instruments)
                    _StickerBadge(
                      label: inst.nameEn,
                      color: colorFromHex(inst.colorHex),
                      unlocked: controller.playedInstruments.contains(inst.id),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Recent Rhythm Games (${controller.sessions.length})',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              if (controller.sessions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Play Beat Party or Copy Beat to collect stickers!'),
                  ),
                )
              else
                for (final session in controller.sessions.take(10)) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.star_rounded, color: Colors.amber),
                      title: Text(
                        session.gameType.label,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text('Matched ${session.beatsHit}/${session.totalBeats} beats'),
                      trailing: Text(
                        '${'★' * session.starsEarned}',
                        style: TextStyle(color: Colors.amber.shade700, fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _StickerBadge extends StatelessWidget {
  const _StickerBadge({
    required this.label,
    required this.color,
    required this.unlocked,
  });

  final String label;
  final Color color;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
        color: unlocked ? color : Theme.of(context).colorScheme.outline,
        size: 18,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: unlocked ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
    );
  }
}
