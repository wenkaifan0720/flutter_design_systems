# Multi-select: `ComicMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`ComicCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`ComicSelect`](select.md) for one answer.
- [`ComicChip`](chips.md) for a few filters above a list.

## How it is made

`ComicMultiSelect<T>(…)`

- `required List<T> values`: The chosen values, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the new list when a value was added or removed.
- `Iterable<T> options = const []`: The options that the list suggests.
- `FutureOr<Iterable<T>> Function(String)? search`: Finds the options for the typed text, instead of `options`.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null searches after every change.
- `String Function(T)? displayStringForOption`: The text of a value; its `toString` when null.
- `T? Function(String)? onCreate`: Makes a value from the typed text, or returns null to refuse it.
- `String? labelText`: The label.
- `String? hintText`: A hint in the empty text line, until there are `maxTags` values.
- `String? helperText`: A text below the field.
- `String? errorText`: The error text under it, in place of `helperText`; null when there is no error.
- `bool enabled = true`: Whether it can be used.
- `int? maxTags`: The most values; null for no limit.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; all can when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicMultiSelect<String>(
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
