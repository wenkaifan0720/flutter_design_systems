# Multi-select in Sketch

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/sketch.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/sketch.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/sketch.md) for a few filters above a list.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Tag a draft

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

void main() => runApp(
  const SketchApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The tags.
- `onChanged`: Called with the new tags.
- `options`: What it offers.
- `onCreate`: Makes a tag of typed text; null takes options only.
- `displayStringForOption`: A tag's label.
- `labelText`: The label above it.
- `hintText`: Text shown while no text is typed.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `maxTags`: The most tags it takes.
- `focusNode`: Its focus node.

API: [SketchTagInput](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
