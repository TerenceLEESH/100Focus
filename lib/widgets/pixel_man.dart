import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 100Focus schoolboy hero — same face language as the app icon
/// (white bowl hair, gray fringe, chunky glasses, kid proportions).
/// Original 8-bit sprite; not third-party IP.
class PixelMan extends StatefulWidget {
  const PixelMan({
    super.key,
    this.size = 96,
    this.animate = true,
  });

  final double size;
  final bool animate;

  @override
  State<PixelMan> createState() => _PixelManState();
}

class _PixelManState extends State<PixelMan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idle;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    if (widget.animate) {
      _idle.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PixelMan oldWidget) {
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
      builder: (context, _) {
        final bounce =
            widget.animate ? Curves.easeInOut.transform(_idle.value) : 0.0;
        final frame = _idle.value > 0.5 ? 1 : 0;
        return Transform.translate(
          offset: Offset(0, -3 * bounce),
          child: CustomPaint(
            size: Size(widget.size, widget.size * 1.15),
            painter: _PixelManPainter(frame: frame),
          ),
        );
      },
    );
  }
}

class _PixelManPainter extends CustomPainter {
  _PixelManPainter({required this.frame});

  final int frame;

  // 16x20 — 0 empty, 1 ink, 2 white, 3 gray (fringe / shorts)
  // Face matches app icon; body is full schoolboy hero.
  static const cols = 16;
  static const rows = 20;

  static const _f0 = <int>[
    // white bowl hair
    0,0,0,0,2,2,2,2,2,2,2,2,0,0,0,0,
    0,0,0,2,2,2,2,2,2,2,2,2,2,0,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    // gray fringe (icon headband)
    0,0,3,3,3,3,3,3,3,3,3,3,3,3,0,0,
    0,0,2,3,3,3,3,3,3,3,3,3,3,2,0,0,
    // face + chunky glasses
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,2,2,1,1,1,2,2,1,1,1,2,2,0,0,
    0,0,2,2,1,2,1,1,1,1,2,1,2,2,0,0,
    0,0,2,2,1,1,1,2,2,1,1,1,2,2,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,2,2,2,2,1,1,1,1,2,2,2,2,0,0, // mouth
    // chin / neck
    0,0,0,0,2,2,2,2,2,2,2,2,0,0,0,0,
    0,0,0,0,0,2,2,2,2,2,2,0,0,0,0,0,
    // shirt collar / torso
    0,0,0,2,2,2,2,2,2,2,2,2,2,0,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    // shorts
    0,0,0,3,3,3,1,1,1,1,3,3,3,0,0,0,
    0,0,0,3,3,3,1,1,1,1,3,3,3,0,0,0,
    // legs / shoes (idle)
    0,0,0,2,2,1,0,0,0,0,1,2,2,0,0,0,
    0,0,0,1,1,1,0,0,0,0,1,1,1,0,0,0,
  ];

  static const _f1 = <int>[
    0,0,0,0,2,2,2,2,2,2,2,2,0,0,0,0,
    0,0,0,2,2,2,2,2,2,2,2,2,2,0,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,3,3,3,3,3,3,3,3,3,3,3,3,0,0,
    0,0,2,3,3,3,3,3,3,3,3,3,3,2,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,2,2,1,1,1,2,2,1,1,1,2,2,0,0,
    0,0,2,2,1,2,1,1,1,1,2,1,2,2,0,0,
    0,0,2,2,1,1,1,2,2,1,1,1,2,2,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,2,2,2,2,1,1,1,1,2,2,2,2,0,0,
    0,0,0,0,2,2,2,2,2,2,2,2,0,0,0,0,
    0,0,0,0,0,2,2,2,2,2,2,0,0,0,0,0,
    0,0,0,2,2,2,2,2,2,2,2,2,2,0,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,2,2,2,2,2,2,2,2,2,2,2,2,0,0,
    0,0,0,3,3,3,1,1,1,1,3,3,3,0,0,0,
    0,0,0,3,3,3,1,1,1,1,3,3,3,0,0,0,
    // walk: legs apart
    0,0,2,2,1,0,0,0,0,0,0,1,2,2,0,0,
    0,1,1,1,0,0,0,0,0,0,0,0,1,1,1,0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = frame == 0 ? _f0 : _f1;
    final px = size.width / cols;
    final py = size.height / rows;
    final paints = <int, Paint>{
      1: Paint()..color = FocusColors.black,
      2: Paint()..color = FocusColors.white,
      3: Paint()..color = const Color(0xFFB4B4B4), // matches icon fringe
    };

    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final v = grid[y * cols + x];
        if (v == 0) continue;
        // Ink on face sits over white so pupils/mouth stay readable
        if (v == 1) {
          canvas.drawRect(
            Rect.fromLTWH(x * px, y * py, px + 0.4, py + 0.4),
            paints[2]!,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(x * px, y * py, px + 0.4, py + 0.4),
          paints[v]!,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelManPainter oldDelegate) =>
      oldDelegate.frame != frame;
}
