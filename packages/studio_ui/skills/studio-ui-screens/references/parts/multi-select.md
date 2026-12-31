# Multi-select: `StudioTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`StudioCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`StudioSelect`](select.md) for one answer.
- [`StudioChip`](chips.md) for a few filters above a list.

## How it is made

`StudioTagInput<T>(…)`

- `required List<T> values`: The values, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `Iterable<T> options = const []`: The options to suggest, when there is no `search`.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, in place of `options`.
- `Duration? debounceDuration`: How long the typing has to stop before `search` runs; null runs it at once.
- `required String Function(T) labelOf`: The text of a value.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds an option in the list in place of the text of `labelOf`, which stays its name.
- `T? Function(String)? onCreate`: Makes a value from the typed text; null only takes `options`.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `int? maxTags`: How many values it can hold; null sets no limit.
- `bool enabled = true`: Whether it can be used.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `String? removeLabel`: The name of the button to remove a value, for a screen reader, which reads the value after it; null says "Remove" in the user's language.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          labelOf: (name) => name,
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
