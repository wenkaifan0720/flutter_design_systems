# Tag in Material 3 Expressive

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/material_expressive.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/material_expressive.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/material_expressive.md) for a state of the whole page.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Label a draft

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? ExpressiveTone.success : ExpressiveTone.neutral,
        ),
        const SizedBox(height: 12),
        ExpressiveOutlinedButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The label text.
- `tone`: The roles it is drawn in.
- `icon`: Supplies the component’s icon.
- `style`: Stateful visual overrides before the badge theme.

API: [ExpressiveTag](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
