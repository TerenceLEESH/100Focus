import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Fold-aware shell: narrow (cover) vs wide (main / unfolded).
/// Treats large width as more breathing room — same mission, not a dashboard.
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

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B1210),
            Color(0xFF0E1A16),
            Color(0xFF0B1418),
          ],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Padding(
            padding: padding ??
                EdgeInsets.symmetric(
                  horizontal: wide ? 48 : 24,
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
                  SizedBox(height: wide ? 24 : 16),
                  bottomBar!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final style = large
        ? Theme.of(context).textTheme.displayMedium
        : Theme.of(context).textTheme.headlineMedium;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '100',
            style: style?.copyWith(color: FocusColors.mint),
          ),
          TextSpan(
            text: 'Focus',
            style: style?.copyWith(color: FocusColors.bone),
          ),
        ],
      ),
    );
  }
}
