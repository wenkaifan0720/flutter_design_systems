# Tag in Material (Flutter)

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/material.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/material.md) for a state of the whole page.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Label a draft

```dart
import 'package:material_ui/material_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(
          avatar: Icon(published ? Icons.check_circle : Icons.edit_outlined),
          label: Text(published ? 'Published' : 'Draft'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: LabelDraft())),
  ),
);
```

## Parameters

- `label`: The chip's label.
- `avatar`: A widget before the label, such as an Icon.
- `onDeleted`: Adds a delete button and is called when it is pressed.
- `backgroundColor`: The chip's fill.
- `side`: The chip's outline.

API: [Chip](https://pub.dev/documentation/material_ui/latest/material_ui/Chip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
