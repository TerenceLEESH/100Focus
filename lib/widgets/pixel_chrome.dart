import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Chunky 8-bit panel / dialog chrome.
class PixelPanel extends StatelessWidget {
  const PixelPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.selected = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: selected ? FocusColors.white : FocusColors.surface,
        border: Border.all(
          color: FocusColors.white,
          width: selected ? 3 : 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: FocusColors.muted,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Hard-edge pixel CTA with a short press squash.
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final IconData? icon;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      lowerBound: 0,
      upperBound: 1,
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  Future<void> _tap() async {
    if (widget.onPressed == null) return;
    await _press.forward();
    await _press.reverse();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bg = !enabled
        ? FocusColors.surface
        : widget.filled
            ? FocusColors.white
            : FocusColors.black;
    final fg = !enabled
        ? FocusColors.mintDim
        : widget.filled
            ? FocusColors.black
            : FocusColors.white;

    return AnimatedBuilder(
      animation: _press,
      builder: (context, _) {
        final t = _press.value;
        return Transform.translate(
          offset: Offset(3 * t, 3 * t),
          child: Padding(
            // Reserve shadow space so layout doesn't jump.
            padding: EdgeInsets.only(right: 4 * (1 - t), bottom: 4 * (1 - t)),
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(
                  color: enabled ? FocusColors.white : FocusColors.line,
                  width: 3,
                ),
                boxShadow: enabled && t < 0.5
                    ? [
                        BoxShadow(
                          color: widget.filled
                              ? FocusColors.muted
                              : FocusColors.white,
                          offset: const Offset(4, 4),
                          blurRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: enabled ? _tap : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, color: fg, size: 16),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: fg, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PixelBrand extends StatelessWidget {
  const PixelBrand({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final style = large
        ? Theme.of(context).textTheme.displayMedium
        : Theme.of(context).textTheme.headlineMedium;
    return Text(
      '100Focus',
      style: style?.copyWith(
        color: FocusColors.white,
        shadows: const [
          Shadow(color: FocusColors.muted, offset: Offset(3, 3)),
        ],
      ),
    );
  }
}
