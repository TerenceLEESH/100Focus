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
            children: [
              const Expanded(child: BrandMark(large: true)),
              IconButton(
                tooltip: 'History',
                onPressed: onOpenHistory,
                icon: const Icon(Icons.history_rounded),
                color: FocusColors.mist,
              ),
            ],
          ),
          bottomBar: FilledButton(
            onPressed: controller.startCommitSession,
            child: const Text('Start Commit session'),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stay off the phone. Calls only.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Pick a duration. Shields and OS blockers arrive in a later milestone—this build proves the commitment UX.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 32),
              Text(
                'Duration',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              DurationPicker(
                selected: controller.selectedDuration,
                onChanged: controller.setDuration,
              ),
              const Spacer(),
              Text(
                'Commit mode · no casual give up',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: FocusColors.mintDim,
                      letterSpacing: 0.3,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
