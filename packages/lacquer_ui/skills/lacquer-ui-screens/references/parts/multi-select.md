# Multi-select: `LacquerTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`LacquerCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`LacquerSelect`](select.md) for one answer.
- [`LacquerChip`](chips.md) for a few filters above a list.

## How it is made

`LacquerTagInput<T>(…)`

- `required List<T> values`: The tags, in order.
- `required ValueChanged<List<T>> onChanged`: Called with the new tags; a disabled input ignores it.
- `Iterable<T> options = const []`: The options that are suggested while the user types.
- `RawOptionSearch<T>? search`: Finds the suggestions for a text, in place of filtering `options`.
- `T? Function(String)? onCreate`: Makes a value from typed text, or returns null to refuse it.
- `String Function(T)? displayStringForOption`: The text of a value; its `toString` when null.
- `bool Function(T)? isOptionEnabled`: Whether a suggestion can be chosen; null means that all can.
- `int? maxTags`: The most tags; null has no limit.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while there are no tags.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTagInput<String>(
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
