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
      bottomBar: FilledButton(
        onPressed: _ready ? widget.onContinue : null,
        child: const Text('Continue'),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandMark(hero: true),
            const SizedBox(height: 28),
            Text(
              'Hard to quit.\nHonest about limits.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),
            Text(
              'Third-party apps cannot true PIN-lock your phone. '
              'We make quitting slow on purpose—and we name the escape hatches.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: FocusColors.muted,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 32),
            _HonestCheck(
              value: _checks[0],
              label: 'Not an OS passcode lockout.',
              onChanged: (v) => setState(() => _checks[0] = v),
            ),
            _HonestCheck(
              value: _checks[1],
              label: 'Calls allowed. Messages silent. FaceTime blocked.',
              onChanged: (v) => setState(() => _checks[1] = v),
            ),
            _HonestCheck(
              value: _checks[2],
              label: 'Emergency exit is multi-step. Broken sessions are logged.',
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
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: FocusColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: value ? FocusColors.white : FocusColors.line,
              width: value ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                value ? Icons.check_box : Icons.check_box_outline_blank,
                color: value ? FocusColors.white : FocusColors.muted,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: FocusColors.white,
                        height: 1.35,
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
