import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _checks = List<bool>.filled(3, false);

  bool get _ready => _checks.every((c) => c);

  @override
  Widget build(BuildContext context) {
    return FoldScaffold(
      topBar: const BrandMark(large: true),
      bottomBar: FilledButton(
        onPressed: _ready ? widget.onContinue : null,
        child: const Text('Continue'),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hard to quit. Honest about limits.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'Third-party apps cannot true PIN-lock your phone. '
              '100Focus blocks distracting apps for a session and makes quitting slow on purpose—but you can still revoke permissions, force-stop, or reboot.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: FocusColors.mist,
                    height: 1.45,
                  ),
            ),
            const SizedBox(height: 28),
            _HonestCheck(
              value: _checks[0],
              label:
                  'I understand 100Focus is not an OS passcode lockout.',
              onChanged: (v) => setState(() => _checks[0] = v),
            ),
            _HonestCheck(
              value: _checks[1],
              label:
                  'Phone calls stay available. Messages stay silent; FaceTime and other chat are treated as distractions.',
              onChanged: (v) => setState(() => _checks[1] = v),
            ),
            _HonestCheck(
              value: _checks[2],
              label:
                  'Emergency exit exists but is multi-step and slow. Broken sessions are logged honestly.',
              onChanged: (v) => setState(() => _checks[2] = v),
            ),
          ],
        ),
      ),
    );
  }
}

class _HonestCheck extends StatelessWidget {
  const _HonestCheck({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: FocusColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value ? FocusColors.mintDim : FocusColors.line,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                value ? Icons.check_circle : Icons.circle_outlined,
                color: value ? FocusColors.mint : FocusColors.mist,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: FocusColors.bone,
                        height: 1.4,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
