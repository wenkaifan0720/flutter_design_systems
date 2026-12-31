# Multi-select: `HologramMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`HologramCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`HologramSelect`](select.md) for one answer.
- [`HologramChip`](chips.md) for a few filters above a list.

## How it is made

`HologramMultiSelect<T>(…)`

- `required List<T> options`: The options.
- `required Set<T> values`: The chosen options.
- `required String Function(T) labelOf`: The text of an option.
- `required ValueChanged<Set<T>>? onChanged`: Called with the chosen options after a change; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, for a field without a label.
- `RawStyle? menuStyle`: The style of the list and its rows, as `HologramMenu.style`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  Set<String> labels = {'Work'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramMultiSelect<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          labelOf: (label) => label,
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}
```
