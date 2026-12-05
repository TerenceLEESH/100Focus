import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';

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
      topBar: const BrandMark(),
      bottomBar: FilledButton(
        onPressed: onDone,
        child: const Text('Back to home'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text(
            broken ? 'Session broken' : 'Session complete',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 14),
          Text(
            broken
                ? 'You ended early after the emergency path. Logged honestly—no shame, just data.'
                : 'You stayed the distance. Phone stayed out of the way.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: FocusColors.muted,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 28),
          _StatRow(label: 'Planned', value: '$planned min'),
          _StatRow(label: 'Elapsed', value: '$elapsed min'),
          _StatRow(
            label: 'Outcome',
            value: broken ? 'BROKEN' : 'COMPLETED',
            emphasize: true,
          ),
          const Spacer(flex: 2),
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
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: FocusColors.white,
                  fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: emphasize ? 1.0 : 0,
                ),
          ),
        ],
      ),
    );
  }
}
