import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rhymes_and_rhythms/app.dart';
import 'package:rhymes_and_rhythms/core/enums.dart';
import 'package:rhymes_and_rhythms/providers/app_controller.dart';
import 'package:rhymes_and_rhythms/repositories/repositories.dart';
import 'package:rhymes_and_rhythms/services/audio_service.dart';
import 'package:rhymes_and_rhythms/services/storage_service.dart';

/// Reads the real bundled JSON files directly from disk so widget tests
/// never stall on FakeAsync asset channel caching across test cases.
class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    return File(key).readAsString();
  }
}

Future<AppController> _createInitializedController(NoopAudioService audio) async {
  final bundle = _DiskAssetBundle();
  final store = InMemoryStore();
  final controller = AppController(
    rhymeRepository: RhymeRepository(bundle: bundle),
    characterRepository: CharacterRepository(bundle: bundle),
    instrumentRepository: InstrumentRepository(bundle: bundle),
    progressRepository: ProgressRepository(StorageService(store)),
    audioService: audio,
  );
  await controller.initialize();
  return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Loads bundled bilingual catalog and renders 4-tab shell', (tester) async {
    final audio = NoopAudioService();
    final controller = await tester.runAsync(() => _createInitializedController(audio));
    addTearDown(controller!.dispose);

    expect(controller.songs.length, 20);
    expect(controller.songs.where((s) => s.language == RhymeLanguage.english).length, 10);
    expect(controller.songs.where((s) => s.language == RhymeLanguage.tamil).length, 10);
    expect(controller.characters.length, 4);
    expect(controller.instruments.length, 6);
    expect(controller.instruments.fold<int>(0, (sum, i) => sum + i.notes.length), 22);

    await tester.pumpWidget(RhymesAndRhythmsApp(controller: controller));
    await tester.pump();

    expect(find.text('Rhymes'), findsOneWidget);
    expect(find.text('Sing'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Games'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Nursery Rhymes (20)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nursery Rhymes (20)'), findsOneWidget);
  });

  testWidgets('Filters Tamil/English songs and toggles favorites', (tester) async {
    final audio = NoopAudioService();
    final controller = await tester.runAsync(() => _createInitializedController(audio));
    addTearDown(controller!.dispose);

    await tester.pumpWidget(RhymesAndRhythmsApp(controller: controller));
    await tester.pump();

    controller.setFilter(LanguageFilter.tamil);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Nursery Rhymes (10)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nursery Rhymes (10)'), findsOneWidget);
    expect(find.text('நிலா நிலா ஓடி வா'), findsOneWidget);

    await controller.toggleFavorite('ta_nila_nila');
    controller.setFilter(LanguageFilter.favorites);
    await tester.pump();
    expect(find.text('Nursery Rhymes (1)'), findsOneWidget);
  });

  testWidgets('Character tap reacts and instrument pad triggers audio & progress', (tester) async {
    final audio = NoopAudioService();
    final controller = await tester.runAsync(() => _createInitializedController(audio));
    addTearDown(controller!.dispose);

    await tester.pumpWidget(RhymesAndRhythmsApp(controller: controller));
    await tester.pump();

    await controller.tapCharacter();
    expect(controller.characterMood, CharacterMood.tapReact);
    expect(audio.playedAssets, isNotEmpty);

    await tester.tap(find.text('Play'));
    await tester.pump();
    expect(find.text('Play Instruments'), findsOneWidget);

    await tester.tap(find.text('Boom'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(controller.playedInstruments, contains('drum'));
    expect(audio.playedAssets, contains('assets/audio/drum_boom.wav'));
  });

  testWidgets('Sing and Games tabs render cleanly', (tester) async {
    final audio = NoopAudioService();
    final controller = await tester.runAsync(() => _createInitializedController(audio));
    addTearDown(controller!.dispose);

    await tester.pumpWidget(RhymesAndRhythmsApp(controller: controller));
    await tester.pump();

    await tester.tap(find.text('Sing'));
    await tester.pump();
    expect(find.text('Sing-Along'), findsOneWidget);
    expect(find.text('Play'), findsWidgets);
    expect(find.byTooltip('Stop'), findsOneWidget);
    expect(find.byTooltip('Replay'), findsOneWidget);
    expect(find.byTooltip('Next'), findsOneWidget);
    expect(find.byTooltip('Previous'), findsOneWidget);

    final firstTitle = controller.activeSong!.titleNative;
    await tester.ensureVisible(find.byTooltip('Next'));
    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    expect(controller.activeSong!.titleNative, isNot(firstTitle));
    await tester.ensureVisible(find.byTooltip('Previous'));
    await tester.tap(find.byTooltip('Previous'));
    await tester.pump();
    expect(controller.activeSong!.titleNative, firstTitle);

    // Play advances lyrics and triggers audio
    await tester.ensureVisible(find.text('Play').first);
    await tester.tap(find.text('Play').first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(audio.playedAssets, isNotEmpty);
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();

    await tester.tap(find.text('Games'));
    await tester.pump();
    expect(find.text('Rhythm Games'), findsOneWidget);
    expect(find.text('Beat Party'), findsOneWidget);
    expect(find.text('Copy Beat'), findsOneWidget);
  });

  testWidgets('Home screen shows large illustrated activity buttons and parent area', (tester) async {
    final audio = NoopAudioService();
    final controller = await tester.runAsync(() => _createInitializedController(audio));
    addTearDown(controller!.dispose);

    await tester.pumpWidget(RhymesAndRhythmsApp(controller: controller));
    await tester.pump();

    expect(find.text('Sing Along'), findsOneWidget);
    expect(find.text('Play Instruments'), findsOneWidget);
    expect(find.text('Rhythm Games'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('For Grown-ups'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('For Grown-ups'), findsOneWidget);
  });
}
