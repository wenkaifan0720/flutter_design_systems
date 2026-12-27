# Tag in Claymorphism

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/clay.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/clay.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/clay.md) for a state of the whole page.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Label a draft

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        ClayButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its word.
- `tone`: Its tint.
- `icon`: An icon before the word.
- `style`: This tag's own style, over ClayThemeData.tagStyle.

API: [ClayTag](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
