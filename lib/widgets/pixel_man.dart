import 'package:material_ui/material_ui.dart';

/// Schoolboy hero poses for home vs focusing screens.
enum PixelManPose {
  /// Standing idle loop — main / onboarding / complete.
  idle,

  /// Running loop — active focusing session.
  run,
}

/// Animated schoolboy sprite (B&W frames from user art).
/// Idle on the main page; run while focusing.
class PixelMan extends StatefulWidget {
  const PixelMan({
    super.key,
    this.size = 96,
    this.animate = true,
    this.pose = PixelManPose.idle,
  });

  final double size;
  final bool animate;
  final PixelManPose pose;

  @override
  State<PixelMan> createState() => _PixelManState();
}

class _PixelManState extends State<PixelMan>
    with SingleTickerProviderStateMixin {
  static const _frameCount = 8;

  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.pose == PixelManPose.run ? 640 : 960,
      ),
    );
    if (widget.animate) {
      _anim.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PixelMan oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pose != widget.pose) {
      _anim.duration = Duration(
        milliseconds: widget.pose == PixelManPose.run ? 640 : 960,
      );
      if (widget.animate) {
        _anim
          ..reset()
          ..repeat();
      }
    }
    if (widget.animate && !_anim.isAnimating) {
      _anim.repeat();
    } else if (!widget.animate && _anim.isAnimating) {
      _anim.stop();
      _anim.value = 0;
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  String get _prefix =>
      widget.pose == PixelManPose.run ? 'run' : 'idle';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final frame = widget.animate
            ? (_anim.value * _frameCount).floor().clamp(0, _frameCount - 1)
            : 0;
        final asset = 'assets/images/schoolboy/${_prefix}_$frame.png';
        return Image(
          image: AssetImage(asset),
          height: widget.size,
          filterQuality: FilterQuality.none,
          isAntiAlias: false,
          gaplessPlayback: true,
        );
      },
    );
  }
}
