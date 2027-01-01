# Multi-select: `MinimalMultiSelect`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`MinimalCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`MinimalSelect`](select.md) for one answer.
- [`MinimalChip`](chips.md) for a few filters above a list.

## How it is made

`MinimalMultiSelect<T>(…)`

- `required List<T> values`: The selected values.
- `ValueChanged<List<T>>? onChanged`: Called with the new values; null disables it.
- `Iterable<T> options = const []`: The options it suggests, without those already selected.
- `RawOptionSearch<T>? search`: Finds the options for the text, in place of `options`.
- `Duration? debounceDuration`: How long to wait after the last letter before calling `search`; null doesn't wait.
- `String Function(T) displayStringForOption`: The text of a value.
- `T? Function(String)? onCreate`: Makes a value from text that isn't an option; return null to refuse it.
- `int? maxTags`: The most tags it takes; null for no limit.
- `String? labelText`: The label above it.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `MinimalStyle? listStyle`: The style of its list, over `MinimalComponentThemes.menu`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalMultiSelect<String>(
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
