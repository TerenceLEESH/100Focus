import 'package:material_ui/material_ui.dart';

/// Idle-standing muscle hero for the END FOCUS EARLY confirm step.
/// Soft bounce + breath squash so he feels alive without looking frantic.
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
      duration: const Duration(milliseconds: 900),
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
            widget.animate ? Curves.easeInOut.transform(_idle.value) : 0.0;
        // Standing idle: rise a few px, slight squash, tiny sway.
        final lift = -4.0 * t;
        final scaleY = 1.0 - 0.03 * t;
        final scaleX = 1.0 + 0.02 * t;
        final sway = 1.2 * (t - 0.5);
        return Transform.translate(
          offset: Offset(sway, lift),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
            child: child,
          ),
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
