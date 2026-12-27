# Multi-select in Material 3 Expressive

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/material_expressive.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material_expressive.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/material_expressive.md) for a few filters above a list.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Tag a draft

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveMultiSelect<String>(
          labelText: 'Labels',
          options: const [
            ExpressiveSelectOption('Work', 'Work'),
            ExpressiveSelectOption('Home', 'Home'),
            ExpressiveSelectOption('Travel', 'Travel'),
          ],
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
  const ExpressiveApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `labelText`: Names the collection of selected tags.
- `options`: Labels available to attach.
- `values`: Labels already on the draft.
- `onChanged`: Receives the updated collection after an addition or removal.

API: [ExpressiveMultiSelect](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
