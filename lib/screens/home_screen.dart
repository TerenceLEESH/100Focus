import 'package:material_ui/material_ui.dart';

import '../services/android_shields.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/duration_picker.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';
import '../widgets/pixel_man.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenHistory,
    required this.onOpenShields,
  });

  final SessionController controller;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenShields;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final shields = controller.shieldStatus;
        return FoldScaffold(
          topBar: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(child: PixelBrand(large: true)),
              if (AndroidShields.isAndroid)
                IconButton(
                  tooltip: 'Android shields',
                  onPressed: onOpenShields,
                  icon: const Icon(Icons.shield_outlined),
                  color: shields.readyForCommit
                      ? FocusColors.white
                      : FocusColors.muted,
                ),
              IconButton(
                tooltip: 'History',
                onPressed: onOpenHistory,
                icon: const Icon(Icons.history_rounded),
                color: FocusColors.muted,
              ),
            ],
          ),
          bottomBar: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AndroidShields.isAndroid
                    ? (shields.readyForCommit
                        ? 'SHIELDS ARMED - USAGE ACCESS ON'
                        : 'SHIELDS WEAK - GRANT USAGE ACCESS')
                    : 'COMMIT MODE - NO CASUAL GIVE UP',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              PixelButton(
                label: 'START COMMIT',
                onPressed: () => controller.startCommitSession(),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: PixelMan(size: 96)),
              const SizedBox(height: 18),
              Text(
                'STAY OFF THE\nPHONE.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Calls only. Pick how long you commit.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (AndroidShields.isAndroid) ...[
                const SizedBox(height: 14),
                Text(
                  shields.readyForCommit
                      ? 'Android pull-back ready. Dialer exempt for incoming calls.'
                      : 'Open the shield icon and grant Usage Access for pull-back.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 28),
              Text(
                'DURATION',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      letterSpacing: 1,
                    ),
              ),
              const SizedBox(height: 12),
              DurationPicker(
                selected: controller.selectedDuration,
                onChanged: controller.setDuration,
              ),
            ],
          ),
        );
      },
    );
  }
}
