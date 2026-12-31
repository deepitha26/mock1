import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../providers/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Settings', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final s = controller.settings;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              SegmentedButton<AppThemePreference>(
                segments: const [
                  ButtonSegment(value: AppThemePreference.system, label: Text('System')),
                  ButtonSegment(value: AppThemePreference.light, label: Text('Light')),
                  ButtonSegment(value: AppThemePreference.dark, label: Text('Dark')),
                ],
                selected: {s.themePreference},
                onSelectionChanged: (set) {
                  controller.updateSettings(s.copyWith(themePreference: set.first));
                },
              ),
              const SizedBox(height: 18),
              SwitchListTile(
                title: const Text('Show Tamil Transliteration'),
                subtitle: const Text('Display English-letter pronunciation below Tamil lyrics'),
                value: s.showTransliteration,
                onChanged: (v) => controller.updateSettings(s.copyWith(showTransliteration: v)),
              ),
              SwitchListTile(
                title: const Text('Sound Effects & Melodies'),
                value: s.soundEnabled,
                onChanged: (v) => controller.updateSettings(s.copyWith(soundEnabled: v)),
              ),
              ListTile(
                title: const Text('Volume'),
                subtitle: Slider(
                  value: s.volume,
                  onChanged: s.soundEnabled
                      ? (v) => controller.updateSettings(s.copyWith(volume: v))
                      : null,
                ),
              ),
              SwitchListTile(
                title: const Text('Reduced Motion'),
                subtitle: const Text('Calm down continuous bouncing animations'),
                value: s.reducedMotion,
                onChanged: (v) => controller.updateSettings(s.copyWith(reducedMotion: v)),
              ),
              const Divider(height: 32),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                  title: const Text(
                    'Reset Stars & Stickers',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Clears progress while keeping theme & language settings'),
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Reset progress?'),
                        content: const Text(
                          'This clears saved stars, favorites, and game history.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await controller.resetProgressOnly();
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
