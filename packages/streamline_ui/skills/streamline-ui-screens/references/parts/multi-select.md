# Multi-select: `StreamlineMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`StreamlineCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`StreamlineSelect`](select.md) for one answer.
- [`StreamlineChip`](chips.md) for a few filters above a list.

## How it is made

`StreamlineMultiSelect<T>(…)`

- `required List<StreamlineSelectItem<T>> items`: The options, in order.
- `required Set<T> values`: The chosen values.
- `required ValueChanged<Set<T>>? onChanged`: Called with the new set of values; null disables the select.
- `String? label`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `StreamlineStyle? menuStyle`: The style of its list, over `StreamlineThemeData.menuStyle`.

## Its pieces

`StreamlineSelectItem<T>(…)`: One option of a `StreamlineSelect`.

- `required T value`: The value it stands for.
- `required String label`: Its label.
- `bool enabled = true`: Whether it can be chosen.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  static const options = ['Work', 'Home', 'Travel'];
  Set<String> labels = {'Work'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineMultiSelect<String>(
          label: 'Labels',
          hintText: 'No labels',
          items: [
            for (final o in options) StreamlineSelectItem(value: o, label: o),
          ],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty
              ? 'No labels'
              : 'Draft labels: ${options.where(labels.contains).join(', ')}',
        ),
      ],
    ),
  );
}
```
