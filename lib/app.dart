import 'package:material_ui/material_ui.dart';

import 'models/session.dart';
import 'screens/active_session_screen.dart';
import 'screens/android_shield_setup_screen.dart';
import 'screens/emergency_exit_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/session_complete_screen.dart';
import 'services/session_store.dart';
import 'state/session_controller.dart';
import 'theme/app_theme.dart';

class HundredFocusApp extends StatefulWidget {
  const HundredFocusApp({super.key});

  @override
  State<HundredFocusApp> createState() => _HundredFocusAppState();
}

class _HundredFocusAppState extends State<HundredFocusApp> {
  SessionController? _controller;
  bool _showHistory = false;
  bool _showShields = false;
  String? _bootError;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    try {
      final store = await SessionStore.open();
      final controller = SessionController(store);
      await controller.bootstrap();
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (e) {
      if (!mounted) return;
      setState(() => _bootError = e.toString());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '100Focus',
      debugShowCheckedModeBanner: false,
      theme: buildFocusTheme(),
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_bootError != null) {
      return Scaffold(
        body: Center(child: Text('Failed to start: $_bootError')),
      );
    }
    final c = _controller;
    if (c == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        if (!c.onboardingSeen) {
          return OnboardingScreen(onContinue: c.completeOnboarding);
        }
        if (_showHistory) {
          return HistoryScreen(
            controller: c,
            onBack: () => setState(() => _showHistory = false),
          );
        }
        if (_showShields) {
          return AndroidShieldSetupScreen(
            onBack: () async {
              await c.refreshShieldStatus();
              if (!mounted) return;
              setState(() => _showShields = false);
            },
          );
        }
        return switch (c.phase) {
          SessionPhase.idle => HomeScreen(
              controller: c,
              onOpenHistory: () => setState(() => _showHistory = true),
              onOpenShields: () => setState(() => _showShields = true),
            ),
          SessionPhase.active => ActiveSessionScreen(controller: c),
          SessionPhase.emergencyConfirm ||
          SessionPhase.emergencyWait ||
          SessionPhase.emergencyPhrase =>
            EmergencyExitScreen(controller: c),
          SessionPhase.complete => SessionCompleteScreen(
              controller: c,
              onDone: c.returnHome,
            ),
        };
      },
    );
  }
}
