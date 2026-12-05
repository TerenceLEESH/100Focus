import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';
import '../widgets/pixel_man.dart';

class SessionCompleteScreen extends StatelessWidget {
  const SessionCompleteScreen({
    super.key,
    required this.controller,
    required this.onDone,
  });

  final SessionController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final session = controller.active;
    final broken = session?.outcome == SessionOutcome.broken;
    final planned = session?.plannedDuration.inMinutes ?? 0;
    final elapsed = session?.elapsed.inMinutes ?? 0;

    return FoldScaffold(
      topBar: const PixelBrand(),
      bottomBar: PixelButton(
        label: 'BACK TO HOME',
        onPressed: onDone,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: PixelMan(size: 72, animate: !broken)),
          const SizedBox(height: 20),
          Text(
            broken ? 'SESSION\nBROKEN' : 'SESSION\nCOMPLETE',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            broken
                ? 'Ended early via emergency path. Logged honestly.'
                : 'You stayed the distance.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _StatRow(label: 'PLANNED', value: '$planned MIN'),
          _StatRow(label: 'ELAPSED', value: '$elapsed MIN'),
          _StatRow(
            label: 'OUTCOME',
            value: broken ? 'BROKEN' : 'DONE',
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: emphasize ? 11 : 10,
                ),
          ),
        ],
      ),
    );
  }
}
