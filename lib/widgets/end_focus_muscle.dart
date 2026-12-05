import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Idle muscle hero for END FOCUS EARLY — slight side-to-side swing only.
class EndFocusMuscle extends StatefulWidget {
  const EndFocusMuscle({
    super.key,
    this.height = 168,
    this.animate = true,
  });

  final double height;
  final bool animate;

  @override
  State<EndFocusMuscle> createState() => _EndFocusMuscleState();
}

class _EndFocusMuscleState extends State<EndFocusMuscle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idle;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.animate) {
      _idle.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant EndFocusMuscle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_idle.isAnimating) {
      _idle.repeat(reverse: true);
    } else if (!widget.animate && _idle.isAnimating) {
      _idle.stop();
      _idle.value = 0;
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _idle,
      builder: (context, child) {
        final t =
            widget.animate ? Curves.easeInOut.transform(_idle.value) : 0.5;
        // Small pendulum swing only (±~2°).
        final angle = (t - 0.5) * 2 * (2 * math.pi / 180);
        return Transform.rotate(
          angle: angle,
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
      child: Image(
        image: const AssetImage('assets/images/end_focus_muscle.png'),
        height: widget.height,
        filterQuality: FilterQuality.none,
        isAntiAlias: false,
        gaplessPlayback: true,
      ),
    );
  }
}
