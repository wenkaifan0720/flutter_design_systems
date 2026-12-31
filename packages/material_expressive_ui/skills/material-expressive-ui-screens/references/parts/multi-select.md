# Multi-select: `ExpressiveMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ExpressiveCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ExpressiveSelect`](select.md) for one answer.
- [`ExpressiveChip`](chips.md) for a few filters above a list.

## How it is made

`ExpressiveMultiSelect<T>(…)`

- `required List<ExpressiveSelectOption<T>> options`: The options, in order.
- `required List<T> values`: The chosen values, in order.
- `required ValueChanged<List<T>>? onChanged`: Called with the new values; null disables it.
- `String? labelText`: The name for a screen reader.
- `String? hintText`: Shown while it is empty.
- `int? maxValues`: The most values that can be chosen; null for no limit.
- `T? Function(String)? onCreate`: Makes a value from a typed text; when null, only `options` can be chosen.
- `bool isError = false`: Whether the value is wrong.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `FutureOr<Iterable<ExpressiveSelectOption<T>>> Function(String)? search`: Finds the options for a text, in place of `options`.
- `Duration? debounceDuration`: How long to wait after the last key before `search` runs; null runs it on every change.

Has to be true: `maxValues == null || maxValues > 0`.

## Its pieces

`ExpressiveSelectOption<T>(value, label, …)`: One option of an `ExpressiveSelect` or an `ExpressiveCombobox`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: What the menu shows in place of `label`.
- `Widget? icon`: An icon before the label.
- `Widget? supportingText`: A second line under the label in the menu.
- `bool enabled = true`: Whether it can be selected.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExpressiveMultiSelect<String>(
          labelText: 'Labels',
          options: const [
            ExpressiveSelectOption('Work', 'Work'),
            ExpressiveSelectOption('Home', 'Home'),
            ExpressiveSelectOption('Travel', 'Travel'),
          ],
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
