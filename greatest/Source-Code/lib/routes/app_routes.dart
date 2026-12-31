import 'package:material_ui/material_ui.dart';

import '../providers/app_controller.dart';
import '../screens/progress_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/parent_gate_dialog.dart';

abstract final class AppRoutes {
  static Future<void> openProgress(BuildContext context, AppController controller) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProgressScreen(controller: controller),
      ),
    );
  }

  static Future<void> openSettingsWithGate(
    BuildContext context,
    AppController controller,
  ) async {
    final unlocked = await ParentGateDialog.show(context);
    if (!unlocked || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: controller),
      ),
    );
  }
}
