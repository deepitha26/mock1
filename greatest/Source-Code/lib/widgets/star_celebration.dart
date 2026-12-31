import 'package:material_ui/material_ui.dart';

import '../utils/scoring.dart';

class StarCelebration extends StatelessWidget {
  const StarCelebration({
    super.key,
    required this.stars,
    required this.scoreText,
    required this.onPlayAgain,
  });

  final int stars;
  final String scoreText;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 48,
                    color: i < stars ? Colors.amber.shade600 : theme.colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              starPraiseMessage(stars),
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(scoreText, style: theme.textTheme.titleMedium),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onPlayAgain,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Play Again'),
            ),
          ],
        ),
      ),
    );
  }
}
