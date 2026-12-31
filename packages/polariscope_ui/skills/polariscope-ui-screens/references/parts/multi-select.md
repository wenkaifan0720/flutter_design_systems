# Multi-select: `PolariscopeTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`PolariscopeCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`PolariscopeSelect`](select.md) for one answer.
- [`PolariscopeChip`](chips.md) for a few filters above a list.

## How it is made

`PolariscopeTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new list of tags.
- `Iterable<T> options = const []`: The options that are suggested while the user types.
- `String Function(T) displayStringForOption = _words`: The text of a tag or an option.
- `T? Function(String)? onCreate`: Makes a tag of the typed text.
- `int? maxTags`: The most tags it holds.
- `List<String> separators = const [',']`: The characters that end a tag, besides Enter.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTagInput<String>(
          label: 'Labels',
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
