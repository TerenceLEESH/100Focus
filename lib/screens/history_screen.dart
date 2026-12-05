import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });

  final SessionController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.history;
        final fmt = DateFormat('MMM d · HH:mm');

        return FoldScaffold(
          topBar: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                color: FocusColors.bone,
              ),
              const SizedBox(width: 4),
              Text('History', style: Theme.of(context).textTheme.headlineMedium),
            ],
          ),
          child: items.isEmpty
              ? Center(
                  child: Text(
                    'No sessions yet.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: FocusColors.mist,
                        ),
                  ),
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final s = items[index];
                    final broken = s.outcome == SessionOutcome.broken;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${s.plannedDuration.inMinutes} min · ${broken ? 'BROKEN' : 'COMPLETED'}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: broken
                                  ? FocusColors.broken
                                  : FocusColors.completed,
                            ),
                      ),
                      subtitle: Text(
                        fmt.format(s.startedAt.toLocal()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
