
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';

class ActiveSessionScreen extends StatefulWidget {
  const ActiveSessionScreen({super.key, required this.controller});

  final SessionController controller;

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathe;

  @override
  void initState() {
    super.initState();
    _breathe = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
  }

  Future<void> _openPhone() async {
    final uri = Uri(scheme: 'tel');
    try {
      final ok = await launchUrl(uri);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Phone affordance stub — dialer exemption lands with Android/iOS shield modules.',
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Phone affordance stub — native dialer exemption not wired yet.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return FoldScaffold(
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: BrandMark(),
              ),
              const Spacer(flex: 2),
              FadeTransition(
                opacity: Tween(begin: 0.55, end: 1.0).animate(
                  CurvedAnimation(parent: _breathe, curve: Curves.easeInOut),
                ),
                child: Text(
                  'Still focusing',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: FocusColors.mist,
                        letterSpacing: 1.2,
                      ),
                ),
              ),
              const SizedBox(height: 18),
              ScaleTransition(
                scale: Tween(begin: 0.98, end: 1.0).animate(
                  CurvedAnimation(parent: _breathe, curve: Curves.easeInOut),
                ),
                child: Text(
                  _format(c.remaining),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        letterSpacing: -2,
                      ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Calm empty state. No give up button.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openPhone,
                  icon: const Icon(Icons.phone_outlined),
                  label: const Text('Phone'),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: c.beginEmergencyExit,
                  style: TextButton.styleFrom(
                    foregroundColor: FocusColors.line,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    'Emergency exit',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: FocusColors.mintDim.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
