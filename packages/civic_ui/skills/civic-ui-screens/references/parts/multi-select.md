# Multi-select: `CivicMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`CivicCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`CivicSelect`](select.md) for one answer.
- [`CivicChip`](chips.md) for a few filters above a list.

## How it is made

`CivicMultiSelect<T>(…)`

- `required List<T> values`: The selected options, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the selected options when one is added or removed.
- `Iterable<T> options = const []`: The options, in order.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `String Function(T)? displayStringForOption`: The text of an option; its `toString` when null.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `String? hintText`: Shown while it is empty.
- `int? maxTags`: How many options can be selected; no limit when null.
- `String? deleteLabel`: What a screen reader says for removing an option; "Remove" in the app's language when null.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:civic_ui/civic_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});
  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicMultiSelect<String>(
        labelText: 'Labels',
        options: const ['Home', 'Travel', 'Work'],
        values: labels,
        onChanged: (next) => setState(() => labels = next),
      ),
      Text(labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}'),
    ],
  );
}
```
