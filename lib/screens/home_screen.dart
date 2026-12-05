import 'package:material_ui/material_ui.dart';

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
  });

  final SessionController controller;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return FoldScaffold(
          topBar: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(child: PixelBrand(large: true)),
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
                'COMMIT MODE - NO CASUAL GIVE UP',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              PixelButton(
                label: 'START COMMIT',
                onPressed: controller.startCommitSession,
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
