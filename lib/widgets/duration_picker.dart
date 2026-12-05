import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pixel_chrome.dart';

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
            selected: selected == d,
            onTap: () => onChanged(d),
          ),
        _Chip(
          label: isCustom ? '${selected.inMinutes}' : 'CUSTOM',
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
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: FocusColors.white, width: 3),
          ),
          title: Text(
            'CUSTOM MIN',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            style: Theme.of(context).textTheme.titleMedium,
            decoration: const InputDecoration(
              hintText: '1-240',
              suffixText: 'MIN',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL'),
            ),
            SizedBox(
              width: 100,
              child: PixelButton(
                label: 'SET',
                onPressed: () {
                  final n = int.tryParse(controller.text.trim());
                  if (n == null || n < 1 || n > 240) return;
                  Navigator.pop(ctx, n);
                },
              ),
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
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? FocusColors.white : FocusColors.black,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: FocusColors.white, width: 3),
            boxShadow: selected
                ? null
                : const [
                    BoxShadow(
                      color: FocusColors.muted,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: selected ? FocusColors.black : FocusColors.white,
                  fontSize: 10,
                ),
          ),
        ),
      ),
    );
  }
}
