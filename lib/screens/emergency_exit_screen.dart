import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';
import '../widgets/end_focus_muscle.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';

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
                child: Text(
                  '< BACK',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          child: switch (c.phase) {
            SessionPhase.emergencyConfirm =>
              _ConfirmStep(onConfirm: c.confirmEmergencyIntent),
            // Legacy wait phase (removed) — skip straight to phrase UI.
            SessionPhase.emergencyWait || SessionPhase.emergencyPhrase =>
              _PhraseStep(
                controller: _phrase,
                error: _error,
                onSubmit: () async {
                  final ok = await c.submitEmergencyPhrase(_phrase.text);
                  if (!ok && mounted) {
                    setState(
                      () => _error = 'Type the phrase exactly.',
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
          'END FOCUS\nEARLY?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        const Center(child: EndFocusMuscle(height: 168)),
        const SizedBox(height: 14),
        Text(
          'Marks session BROKEN. Next step: type the confirm phrase.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const Spacer(),
        PixelButton(
          label: 'YES - CONTINUE',
          onPressed: onConfirm,
        ),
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
          'TYPE TO\nCONFIRM',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'Enter exactly:\n${SessionController.emergencyPhrase}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: controller,
          autocorrect: false,
          textCapitalization: TextCapitalization.characters,
          style: Theme.of(context).textTheme.titleMedium,
          decoration: InputDecoration(
            hintText: SessionController.emergencyPhrase,
            errorText: error,
          ),
          onSubmitted: (_) => onSubmit(),
        ),
        const Spacer(),
        PixelButton(
          label: 'BREAK SESSION',
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
