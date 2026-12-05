import 'package:material_ui/material_ui.dart';

import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';
import '../widgets/pixel_man.dart';

class ActiveSessionScreen extends StatefulWidget {
  const ActiveSessionScreen({super.key, required this.controller});

  final SessionController controller;

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen>
    with TickerProviderStateMixin {
  late final AnimationController _blink;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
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
                child: PixelBrand(),
              ),
              const Spacer(flex: 2),
              const PixelMan(size: 110),
              const SizedBox(height: 18),
              FadeTransition(
                opacity: Tween(begin: 0.35, end: 1.0).animate(
                  CurvedAnimation(parent: _blink, curve: Curves.easeInOut),
                ),
                child: Text(
                  'FOCUSING',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        letterSpacing: 1,
                        color: FocusColors.muted,
                      ),
                ),
              ),
              const SizedBox(height: 14),
              ScaleTransition(
                scale: Tween(begin: 0.97, end: 1.0).animate(
                  CurvedAnimation(parent: _blink, curve: Curves.easeInOut),
                ),
                child: Text(
                  _format(c.remaining),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontSize: 28,
                      ),
                ),
              ),
              if (c.shieldWarning != null) ...[
                const SizedBox(height: 12),
                Text(
                  c.shieldWarning!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (c.distractionNudge != null) ...[
                const SizedBox(height: 16),
                _DistractionNudgeBanner(
                  message: c.distractionNudge!,
                  onDismiss: c.clearDistractionNudge,
                ),
              ],
              const Spacer(flex: 3),
              TextButton(
                onPressed: c.beginEmergencyExit,
                style: TextButton.styleFrom(
                  foregroundColor: FocusColors.line,
                  visualDensity: VisualDensity.compact,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'emergency exit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: FocusColors.line,
                        fontSize: 7,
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

class _DistractionNudgeBanner extends StatelessWidget {
  const _DistractionNudgeBanner({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FocusColors.ink,
        border: Border.all(color: FocusColors.line, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: FocusColors.white,
                      height: 1.35,
                      fontSize: 8,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onDismiss,
              style: TextButton.styleFrom(
                foregroundColor: FocusColors.white,
                visualDensity: VisualDensity.compact,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              ),
              child: Text(
                'OK',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: FocusColors.white,
                      fontSize: 8,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
