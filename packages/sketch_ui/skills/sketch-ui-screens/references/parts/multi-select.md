# Multi-select: `SketchTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`SketchCheckboxGroup`](checkbox-group.md) for a few answers that can all be in view.
- [`SketchSelect`](select.md) for one answer.
- [`SketchChip`](chips.md) for a few filters above a list.

## How it is made

`SketchTagInput<T>(…)`

- `required List<T> values`: The tags.
- `required ValueChanged<List<T>> onChanged`: Called with the new tags.
- `Iterable<T> options = const []`: The options to suggest.
- `T? Function(String)? onCreate`: Makes a new value from the text; null allows only `options`.
- `String Function(T) displayStringForOption = _defaultLabel`: The text of a value.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds the row of an option in the list, in place of its text.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `int? maxTags`: How many values it can hold; null sets no limit.
- `FocusNode? focusNode`: The focus node; null creates one.
- `SketchStyle? menuStyle`: The style of the list; it overrides `SketchThemeData.menuStyle`.

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchTagInput<String>(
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
