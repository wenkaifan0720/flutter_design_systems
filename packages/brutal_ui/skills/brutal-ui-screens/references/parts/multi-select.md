# Multi-select: `BrutalTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`BrutalCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`BrutalSelect`](select.md) for one answer.
- [`BrutalChip`](chips.md) for a few filters above a list.

## How it is made

`BrutalTagInput<T>(…)`

- `required List<T> values`: The values.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `Iterable<T> options = const []`: The options, when there is no `search`.
- `RawOptionSearch<T>? search`: Finds the options for a text, instead of `options`.
- `Duration? debounceDuration`: How long the user has to stop typing before `search` runs; null runs it for every letter.
- `required String Function(T) displayStringForOption`: The text of a value.
- `T? Function(String)? onCreate`: Makes a value from a text that is no option; null allows only options.
- `String? labelText`: The label above the field.
- `String? hintText`: The text in the empty field.
- `String? helperText`: The help text below the field.
- `String? errorText`: The error text below the field.
- `int? maxTags`: The greatest number of tags; null for any.
- `bool enabled = true`: Whether the field is enabled.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; null allows all.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          displayStringForOption: (name) => name,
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
