import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Fold-aware shell: narrow (cover) vs wide (main / unfolded).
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
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            FocusColors.nearBlack,
            FocusColors.black,
            Color(0xFF050505),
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
                  vertical: wide ? 28 : 18,
                ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (topBar != null) ...[
                  topBar!,
                  SizedBox(height: wide ? 32 : 24),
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
  const BrandMark({super.key, this.large = false, this.hero = false});

  final bool large;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final style = hero
        ? theme.displayLarge
        : large
            ? theme.displayMedium
            : theme.headlineMedium;
    return Text(
      '100Focus',
      style: style?.copyWith(
        color: FocusColors.white,
        fontWeight: FontWeight.w700,
        letterSpacing: hero ? -1.6 : -1.0,
      ),
    );
  }
}
