import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// High-contrast B&W pointer sprite for the emergency confirm step.
/// Muscular bust: flexed left arm + foreshortened pointing right hand.
class PixelPointer extends StatefulWidget {
  const PixelPointer({
    super.key,
    this.size = 168,
    this.animate = true,
  });

  final double size;
  final bool animate;

  @override
  State<PixelPointer> createState() => _PixelPointerState();
}

class _PixelPointerState extends State<PixelPointer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (widget.animate) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final t =
            widget.animate ? Curves.easeInOut.transform(_pulse.value) : 0.0;
        return Transform.translate(
          offset: Offset(t * 2, -t * 2),
          child: CustomPaint(
            size: Size(widget.size, widget.size * 0.9),
            painter: const _PixelPointerPainter(),
          ),
        );
      },
    );
  }
}

class _PixelPointerPainter extends CustomPainter {
  const _PixelPointerPainter();

  // 24x20 — 0 empty, 1 ink detail, 2 white (skin/muscle), 3 gray (jacket)
  static const cols = 24;
  static const rows = 20;
  static const _grid = <int>[
    // 0-2 hair
    0,0,0,0,0,0,0,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,
    // 3-8 face
    0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,
    0,0,0,0,0,2,1,1,2,2,2,1,1,2,2,2,0,0,0,0,0,0,0,0,
    0,0,0,0,0,2,1,2,2,2,2,1,2,2,2,2,0,0,0,0,0,0,0,0,
    0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,
    0,0,0,0,0,2,2,2,1,1,1,2,2,2,2,2,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,0,
    // 9-10 neck / bow
    0,0,0,0,0,0,0,2,1,2,2,2,1,2,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,2,1,2,1,1,1,2,1,2,0,0,0,0,0,0,0,0,0,
    // 11 shoulders: left flexed arm starts, jacket, right pointing hand
    //     L-arm bicep--------  jacket/chest  --------R hand
    0,0,2,2,2,0,3,3,3,2,2,2,2,2,3,3,3,0,0,2,2,0,0,0,
    0,2,2,2,2,2,3,3,2,2,1,2,2,1,2,3,3,3,2,2,2,2,0,0,
    2,2,2,1,2,2,3,2,2,2,2,1,1,2,2,2,3,2,2,2,2,2,2,0,
    2,2,1,2,2,0,3,2,2,2,2,2,2,2,2,2,3,2,2,2,2,2,2,0,
    0,2,2,2,0,0,3,3,2,2,1,2,2,1,2,3,3,0,2,2,2,2,0,0,
    0,0,2,0,0,0,3,3,3,2,2,2,2,2,3,3,0,0,0,2,2,0,0,0,
    // 17-19 lower torso / abs + jacket hem + left forearm curl
    0,0,0,0,0,0,0,3,3,2,1,2,1,2,3,3,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,3,3,2,2,2,3,3,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,0,0,0,0,3,3,3,3,3,0,0,0,0,0,0,0,0,0,0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final px = size.width / cols;
    final py = size.height / rows;
    final paints = <int, Paint>{
      1: Paint()..color = FocusColors.black,
      2: Paint()..color = FocusColors.white,
      3: Paint()..color = FocusColors.soft,
    };

    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final v = _grid[y * cols + x];
        if (v == 0) continue;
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
  bool shouldRepaint(covariant _PixelPointerPainter oldDelegate) => false;
}
