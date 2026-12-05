
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';

class EmergencyExitScreen extends StatefulWidget {
  const EmergencyExitScreen({super.key, required this.controller});

  final SessionController controller;

  @override
  State<EmergencyExitScreen> createState() => _EmergencyExitScreenState();
}

class _EmergencyExitScreenState extends State<EmergencyExitScreen> {
  final _phrase = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return FoldScaffold(
          topBar: Row(
            children: [
              TextButton(
                onPressed: c.cancelEmergencyExit,
                child: const Text('← Back to session'),
              ),
            ],
          ),
          child: switch (c.phase) {
            SessionPhase.emergencyConfirm =>
              _ConfirmStep(onConfirm: c.confirmEmergencyIntent),
            SessionPhase.emergencyWait => _WaitStep(
                remaining: c.emergencyRemaining,
                format: _format,
              ),
            SessionPhase.emergencyPhrase => _PhraseStep(
                controller: _phrase,
                error: _error,
                onSubmit: () async {
                  final ok = await c.submitEmergencyPhrase(_phrase.text);
                  if (!ok && mounted) {
                    setState(
                      () => _error = 'Type the phrase exactly to continue.',
                    );
                  }
                },
              ),
            _ => const SizedBox.shrink(),
          },
        );
      },
    );
  }
}

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'End focus early?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'This marks the session BROKEN. Quitting is slow on purpose—not a trap, not a one-tap give up.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: FocusColors.mist,
                height: 1.45,
              ),
        ),
        const Spacer(),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: FocusColors.broken,
            foregroundColor: FocusColors.ink,
          ),
          onPressed: onConfirm,
          child: const Text('Yes — continue emergency exit'),
        ),
      ],
    );
  }
}

class _WaitStep extends StatelessWidget {
  const _WaitStep({required this.remaining, required this.format});

  final Duration remaining;
  final String Function(Duration) format;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(),
        Text(
          'Wait',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: FocusColors.mist,
                letterSpacing: 1.4,
              ),
        ),
        const SizedBox(height: 16),
        Text(
          format(remaining),
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: FocusColors.broken,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
        const SizedBox(height: 16),
        Text(
          'Wrong-password energy. No shortcuts.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}

class _PhraseStep extends StatelessWidget {
  const _PhraseStep({
    required this.controller,
    required this.error,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String? error;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Type to confirm',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'Enter exactly:\n${SessionController.emergencyPhrase}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: FocusColors.mist,
                height: 1.45,
              ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: controller,
          autocorrect: false,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            hintText: SessionController.emergencyPhrase,
            errorText: error,
          ),
          onSubmitted: (_) => onSubmit(),
        ),
        const Spacer(),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: FocusColors.broken,
            foregroundColor: FocusColors.ink,
          ),
          onPressed: onSubmit,
          child: const Text('Break session'),
        ),
      ],
    );
  }
}
