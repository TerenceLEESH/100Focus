import 'package:material_ui/material_ui.dart';

import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/duration_picker.dart';
import '../widgets/fold_scaffold.dart';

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
              const Expanded(child: BrandMark(large: true)),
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
                'Commit mode · no casual give up',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: controller.startCommitSession,
                child: const Text('Start Commit session'),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stay off the phone.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Calls only. Pick how long you commit.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: FocusColors.muted,
                    ),
              ),
              const SizedBox(height: 36),
              Text(
                'DURATION',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      letterSpacing: 1.4,
                      color: FocusColors.mintDim,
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
