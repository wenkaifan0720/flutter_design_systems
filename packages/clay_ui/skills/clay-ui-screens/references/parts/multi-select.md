# Multi-select: `ClayTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ClayCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ClaySelect`](select.md) for one answer.
- [`ClayChip`](chips.md) for a few filters above a list.

## How it is made

`ClayTagInput<T>(…)`

- `required List<T> values`: The values, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `Iterable<T> options = const []`: The options to suggest.
- `RawOptionSearch<T>? search`: Finds the options for the text, in place of a filter over `options`.
- `T? Function(String)? onCreate`: Makes a new value from the text; null allows only `options`.
- `String Function(T)? displayStringForOption`: The text of a value; null uses its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `int? maxTags`: How many values it can hold; null sets no limit.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayTagInput<String>(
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
