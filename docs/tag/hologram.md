# Tag in Hologram

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/hologram.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/hologram.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hologram.md) for a state of the whole page.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Label a draft

A chip with no `onSelected` is a tag: no tab stop, read as its words.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramChip(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? HologramTone.success : null,
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The words.
- `icon`: A glyph before the words.
- `tone`: A status the tag speaks in: info, success, warning or danger.
- `onSelected`: Null for a tag: it is a reading, not a control.

API: [HologramChip](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
