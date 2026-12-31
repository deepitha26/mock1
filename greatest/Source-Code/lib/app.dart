import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/app_controller.dart';
import 'screens/home_screen.dart';
import 'screens/instruments_screen.dart';
import 'screens/karaoke_screen.dart';
import 'screens/rhythm_games_screen.dart';
import 'theme/app_theme.dart';

class RhymesAndRhythmsApp extends StatelessWidget {
  const RhymesAndRhythmsApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final destinations = <Widget>[
          HomeScreen(controller: controller),
          KaraokeScreen(controller: controller),
          InstrumentsScreen(controller: controller),
          RhythmGamesScreen(controller: controller),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.settings.themeMode,
          home: Scaffold(
            body: controller.isLoaded
                ? IndexedStack(
                    index: controller.selectedTabIndex,
                    children: destinations,
                  )
                : const Center(child: CircularProgressIndicator()),
            bottomNavigationBar: NavigationBar(
              selectedIndex: controller.selectedTabIndex,
              onDestinationSelected: controller.selectTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.music_note_outlined),
                  selectedIcon: Icon(Icons.music_note_rounded),
                  label: 'Rhymes',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mic_none_outlined),
                  selectedIcon: Icon(Icons.mic_rounded),
                  label: 'Sing',
                ),
                NavigationDestination(
                  icon: Icon(Icons.piano_outlined),
                  selectedIcon: Icon(Icons.piano_rounded),
                  label: 'Play',
                ),
                NavigationDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(Icons.sports_esports_rounded),
                  label: 'Games',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
