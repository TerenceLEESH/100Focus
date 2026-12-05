import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class DurationPicker extends StatelessWidget {
  const DurationPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Duration selected;
  final ValueChanged<Duration> onChanged;

  static const presets = <Duration>[
    Duration(minutes: 25),
    Duration(minutes: 45),
    Duration(minutes: 90),
  ];

  @override
  Widget build(BuildContext context) {
    final isCustom = !presets.any((d) => d == selected);

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final d in presets)
          _Chip(
            label: '${d.inMinutes}',
            suffix: 'min',
            selected: selected == d,
            onTap: () => onChanged(d),
          ),
        _Chip(
          label: isCustom ? '${selected.inMinutes}' : 'Custom',
          suffix: isCustom ? 'min' : null,
          selected: isCustom,
          onTap: () => _pickCustom(context),
        ),
      ],
    );
  }

  Future<void> _pickCustom(BuildContext context) async {
    final controller = TextEditingController(
      text: selected.inMinutes.clamp(1, 240).toString(),
    );
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: FocusColors.elevated,
          title: const Text('Custom minutes'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: '1–240',
              suffixText: 'min',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final n = int.tryParse(controller.text.trim());
                if (n == null || n < 1 || n > 240) return;
                Navigator.pop(ctx, n);
              },
              child: const Text('Set'),
            ),
          ],
        );
      },
    );
    if (result != null) {
      onChanged(Duration(minutes: result));
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.suffix,
  });

  final String label;
  final String? suffix;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? FocusColors.white : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? FocusColors.white : FocusColors.line,
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: selected ? FocusColors.black : FocusColors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: 4),
                Text(
                  suffix!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: selected
                            ? FocusColors.black.withValues(alpha: 0.55)
                            : FocusColors.muted,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
