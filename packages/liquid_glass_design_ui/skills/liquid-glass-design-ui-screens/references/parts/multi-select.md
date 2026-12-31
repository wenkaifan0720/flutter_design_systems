# Multi-select: `GlassTagInput`

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [`GlassCheckbox`](checkbox-group.md) for a few answers that can all be in view.
- [`GlassMenuPicker`](select.md) for one answer.
- [`GlassChip`](chips.md) for a few filters above a list.

## How it is made

`GlassTagInput<T>(…)`

- `required List<T> values`: The values chosen, in order.
- `required ValueChanged<List<T>>? onChanged`: Called with the new list when a tag is added or removed; null: it can't be used, and is faint.
- `Iterable<T> options = const []`: What typing suggests, less what is chosen: those whose words contain what is typed.
- `String Function(T) labelOf = _words`: A value's words, on its tag and in the list.
- `Widget? Function(T)? iconOf`: A small mark before a value's words, on its tag and in the list; null: none.
- `T? Function(String)? onCreate`: Makes a value of words typed that no suggestion is, or null to refuse them; when null only suggestions are taken.
- `String? hintText`: Words shown while there are no tags and nothing is typed.
- `int? maxTags`: The most tags it takes; null for no limit.
- `GlassTextFieldStyle? fieldStyle`: The field round the tags: a white box with a line with a Mac's sizes and a soft grey capsule elsewhere when null; or as asked, also a capsule of glass or no box.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: What is wrong with the tags, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Tag a draft

Add Home or Travel to the draft, then remove one again. The list below shows what is left.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassTagInput<String>(
          semanticLabel: 'Labels',
          hintText: 'Labels',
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
