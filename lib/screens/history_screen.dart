import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';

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
        final fmt = DateFormat('MMM d HH:mm');

        return FoldScaffold(
          topBar: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                color: FocusColors.white,
              ),
              const SizedBox(width: 4),
              Text(
                'HISTORY',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          child: items.isEmpty
              ? Center(
                  child: Text(
                    'NO SESSIONS YET.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final s = items[index];
                    final broken = s.outcome == SessionOutcome.broken;
                    return PixelPanel(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.plannedDuration.inMinutes} MIN - ${broken ? 'BROKEN' : 'DONE'}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontSize: 9,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            fmt.format(s.startedAt.toLocal()),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
