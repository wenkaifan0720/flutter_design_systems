# Multi-select: `KeycapTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`KeycapCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`KeycapSelect`](select.md) for one answer.
- [`KeycapChip`](chips.md) for a few filters above a list.

## How it is made

`KeycapTagInput<T>(…)`

- `required List<T> values`: The values, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `List<T> options = const []`: The options to suggest.
- `RawOptionSearch<T>? search`: Finds the options for the text, in place of a filter over `options`.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `T? Function(String)? onCreate`: Makes a new value from the text; null allows only `options`.
- `String Function(T)? displayStringForOption`: Returns the text of an option; null uses its `toString`.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `String? deleteLabel`: The name of the button that removes a value, for a screen reader; null uses a text in the user's language.
- `int? maxTags`: How many values it can hold; null sets no limit.
- `bool enabled = true`: Whether it can be used.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapTagInput<String>(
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
