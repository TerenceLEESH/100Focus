import 'package:material_ui/material_ui.dart';

import '../services/android_shields.dart';
import '../theme/app_theme.dart';
import '../widgets/fold_scaffold.dart';
import '../widgets/pixel_chrome.dart';

/// M3 setup: Usage Access (required), DND policy (recommended), Wellbeing helper.
class AndroidShieldSetupScreen extends StatefulWidget {
  const AndroidShieldSetupScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<AndroidShieldSetupScreen> createState() =>
      _AndroidShieldSetupScreenState();
}

class _AndroidShieldSetupScreenState extends State<AndroidShieldSetupScreen>
    with WidgetsBindingObserver {
  AndroidShieldStatus _status = AndroidShieldStatus.unsupported;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final status = await AndroidShields.getStatus();
    if (!mounted) return;
    setState(() {
      _status = status;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FoldScaffold(
      topBar: Row(
        children: [
          TextButton(
            onPressed: widget.onBack,
            child: Text(
              '< BACK',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
      bottomBar: PixelButton(
        label: _status.readyForCommit ? 'SHIELDS READY' : 'REFRESH STATUS',
        onPressed: _status.readyForCommit ? widget.onBack : _refresh,
      ),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ANDROID\nSHIELDS',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Hybrid / Play-safer path. Usage Access watches distraction apps. Away reminders fire on a Fibonacci schedule: 5 → 3 → 2 → 1 → 1 minutes (at 5 / 8 / 10 / 11 / 12 min away). Tap a reminder to return. Incoming calls stay allowed via dialer exemption.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  _StatusRow(
                    label: 'USAGE ACCESS',
                    ok: _status.usageAccess,
                    detail: _status.usageAccess
                        ? 'Granted — monitor can time away reminders'
                        : 'Required — grant for Commit away tracking',
                    actionLabel: 'OPEN',
                    onAction: () async {
                      await AndroidShields.openUsageAccessSettings();
                    },
                  ),
                  _StatusRow(
                    label: 'NOTIFICATIONS',
                    ok: _status.notificationsEnabled,
                    detail: _status.notificationsEnabled
                        ? 'On — distraction nudges can alert you'
                        : 'Required for “Hey — still focusing” alerts',
                    actionLabel: _status.notificationsEnabled ? 'OPEN' : 'ALLOW',
                    onAction: () async {
                      if (_status.notificationsEnabled) {
                        await AndroidShields.openAppNotificationSettings();
                      } else {
                        final ok =
                            await AndroidShields.requestPostNotifications();
                        if (!ok) {
                          await AndroidShields.openAppNotificationSettings();
                        }
                        await _refresh();
                      }
                    },
                  ),
                  _StatusRow(
                    label: 'DND POLICY',
                    ok: _status.notificationPolicyAccess,
                    detail: _status.notificationPolicyAccess
                        ? 'Granted — priority filter can quiet banners'
                        : 'Recommended — helps silence Messages banners',
                    actionLabel: 'OPEN',
                    onAction: () async {
                      await AndroidShields.openNotificationPolicySettings();
                    },
                  ),
                  _StatusRow(
                    label: 'DIALER EXEMPT',
                    ok: _status.dialerPackage != null,
                    detail: _status.dialerPackage == null
                        ? 'No default dialer detected'
                        : _status.dialerPackage!,
                    actionLabel: null,
                    onAction: null,
                  ),
                  if (_status.multiWindow) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Multi-window detected. Shields stay OS-wide; split-screen away time still counts.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'KNOWN ESCAPE HATCHES',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          letterSpacing: 1,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Revoke Usage Access, force-stop, uninstall, reboot, Safe Mode, OEM power menus, and notification shade shortcuts can still leave Focus. We make quitting hard — we do not claim true OS PIN lockout.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.ok,
    required this.detail,
    required this.actionLabel,
    required this.onAction,
  });

  final String label;
  final bool ok;
  final String detail;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                ok ? '[ON]' : '[OFF]',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ok ? FocusColors.white : FocusColors.muted,
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: () => onAction!(),
                  child: Text(
                    actionLabel!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(detail, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Container(height: 2, color: FocusColors.line),
        ],
      ),
    );
  }
}
