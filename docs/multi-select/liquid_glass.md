# Multi-select in Liquid Glass

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/liquid_glass.md) for a few filters above a list.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Tag a draft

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

void main() => runApp(
  const GlassApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The values chosen, in order.
- `onChanged`: Called with the new list when a tag is added or removed; null: it can't be used, and is faint.
- `options`: What typing suggests, less what is chosen: those whose words contain what is typed.
- `onCreate`: Makes a value of words typed that no suggestion is, or null to refuse them; when null only suggestions are taken.
- `labelOf`: A value's words, on its tag and in the list.
- `hintText`: Words shown while there are no tags and nothing is typed.
- `maxTags`: The most tags it takes; null for no limit.
- `semanticLabel`: The name for a screen reader.

API: [GlassTagInput](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
