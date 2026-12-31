# Multi-select: `NeumorphicMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`NeumorphicCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`NeumorphicSelect`](select.md) for one answer.
- [`NeumorphicChip`](chips.md) for a few filters above a list.

## How it is made

`NeumorphicMultiSelect<T>(…)`

- `required List<T> values`: The chosen values, in order.
- `required ValueChanged<List<T>>? onChanged`: Called with the new list; null disables it.
- `List<T> options = const []`: The options, in order.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `Duration? debounceDuration`: How long to wait after typing before `search` is called; null doesn't wait.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String Function(T)? displayStringForOption`: The text of a value; null uses its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `T? Function(String)? onCreate`: Creates a value from the typed text, on Enter or a comma; null allows only `options`.
- `int? maxTags`: The most values it holds; null sets no limit.
- `String? errorText`: The error text under it.
- `String? helperText`: The help text under it.

Has to be true: `(maxTags ?? 1) > 0`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicMultiSelect<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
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
