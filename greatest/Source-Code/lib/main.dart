import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/app_controller.dart';
import 'repositories/repositories.dart';
import 'services/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SharedPrefsStore.create();
  final storage = StorageService(store);

  final controller = AppController(
    rhymeRepository: RhymeRepository(),
    characterRepository: CharacterRepository(),
    instrumentRepository: InstrumentRepository(),
    progressRepository: ProgressRepository(storage),
    audioService: BundledAudioService(),
  );
  await controller.initialize();

  runApp(RhymesAndRhythmsApp(controller: controller));
}
