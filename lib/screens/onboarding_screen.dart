import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';
import '../widgets/pixel_man.dart';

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
      bottomBar: PixelButton(
        label: 'CONTINUE',
        onPressed: _ready ? widget.onContinue : null,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PixelBrand(large: true),
            const SizedBox(height: 16),
            const Center(child: PixelMan(size: 88)),
            const SizedBox(height: 20),
            Text(
              'HARD TO QUIT.\nHONEST ABOUT\nLIMITS.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'Third-party apps cannot true PIN-lock your phone. Quitting is slow on purpose.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            _HonestCheck(
              value: _checks[0],
              label: 'Not an OS passcode lockout. Escape hatches remain.',
              onChanged: (v) => setState(() => _checks[0] = v),
            ),
            _HonestCheck(
              value: _checks[1],
              label: 'Incoming calls OK. Messages silent. Chat blocked.',
              onChanged: (v) => setState(() => _checks[1] = v),
            ),
            _HonestCheck(
              value: _checks[2],
              label: 'Android: Fibonacci away reminders + dialer exempt.',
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
        child: PixelPanel(
          selected: value,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value ? '[X]' : '[ ]',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: value ? FocusColors.black : FocusColors.white,
                      fontSize: 10,
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: value ? FocusColors.black : FocusColors.white,
                        fontSize: 8,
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
