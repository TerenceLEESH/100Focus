import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pixel_chrome.dart';

/// Fold-aware shell with 8-bit backdrop.
class FoldScaffold extends StatelessWidget {
  const FoldScaffold({
    super.key,
    required this.child,
    this.topBar,
    this.bottomBar,
    this.padding,
  });

  final Widget child;
  final Widget? topBar;
  final Widget? bottomBar;
  final EdgeInsetsGeometry? padding;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= 600 ||
      MediaQuery.sizeOf(context).width >= 700;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final size = MediaQuery.sizeOf(context);
    final hingeSafe = wide && size.height > size.width * 0.9;

    return ColoredBox(
      color: FocusColors.black,
      child: CustomPaint(
        painter: const _DitherPainter(),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Padding(
              padding: padding ??
                  EdgeInsets.symmetric(
                    horizontal: wide ? 48 : 20,
                    vertical: wide ? 28 : 16,
                  ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (topBar != null) ...[
                    topBar!,
                    SizedBox(height: wide ? 28 : 20),
                  ],
                  Expanded(
                    child: hingeSafe
                        ? Align(
                            alignment: const Alignment(0, -0.35),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: child,
                            ),
                          )
                        : Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: wide ? 560 : double.infinity,
                              ),
                              child: child,
                            ),
                          ),
                  ),
                  if (bottomBar != null) ...[
                    SizedBox(height: wide ? 24 : 14),
                    bottomBar!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.large = false, this.hero = false});

  final bool large;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    return PixelBrand(large: large || hero);
  }
}

class _DitherPainter extends CustomPainter {
  const _DitherPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF151515);
    const step = 6.0;
    for (var y = 0.0; y < size.height; y += step) {
      for (var x = (y ~/ step) % 2 == 0 ? 0.0 : step / 2; x < size.width; x += step) {
        canvas.drawRect(Rect.fromLTWH(x, y, 1.5, 1.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
