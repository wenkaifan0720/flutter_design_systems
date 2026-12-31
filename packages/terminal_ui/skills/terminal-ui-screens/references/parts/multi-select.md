# Multi-select: `TermTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`TermCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`TermSelect`](select.md) for one answer.
- [`TermChip`](chips.md) for a few filters above a list.

## How it is made

`TermTagInput<T>(…)`

- `required List<T> values`: The values.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `List<T> options = const []`: The options, for a field without `search`.
- `String Function(T)? displayStringForOption`: The text of a value; null takes its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `T? Function(String)? onCreate`: Makes a value from a text that isn't among the options; null allows only `options`.
- `String? labelText`: The label, in the top of the frame.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `int? maxTags`: The greatest number of tags; null has no limit.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, such as on a server.
- `Duration? debounceDuration`: How long the typing must stop before `search` is called; null calls it after every change.
- `String? loadingText`: Shown while `search` runs; null takes `TermLocalizations.searchingLabel`.
- `String? searchFailedText`: Shown when `search` fails; null takes `TermLocalizations.searchFailedLabel`.
- `String? retryText`: The label of the row that searches again; null takes `TermLocalizations.retryLabel`.
- `String? errorText`: The error text under it, in place of `helperText`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTagInput<String>(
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
