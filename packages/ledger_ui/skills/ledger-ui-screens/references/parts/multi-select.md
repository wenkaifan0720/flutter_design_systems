# Multi-select: `LedgerMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`LedgerCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`LedgerSelect`](select.md) for one answer.
- [`LedgerChip`](chips.md) for a few filters above a list.

## How it is made

`LedgerMultiSelect<T>(…)`

- `required List<T> values`: The chosen values.
- `required ValueChanged<List<T>> onChanged`: Called with the new values.
- `Iterable<T> options = const []`: The options it suggests.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String Function(T)? displayStringForOption`: The text of a value; null takes its `toString`.
- `T? Function(String)? onCreate`: Makes a value from a text that isn't an option; null allows only options.
- `int? maxTags`: The most values it takes; null for no limit.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.

Has to be true: `maxTags == null || maxTags >= 1`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = [];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerMultiSelect<String>(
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
