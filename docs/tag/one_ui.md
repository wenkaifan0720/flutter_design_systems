# Tag in One UI

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/one_ui.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/one_ui.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/one_ui.md) for a state of the whole page.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Label a draft

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? OneTone.success : OneTone.neutral,
        ),
        const SizedBox(height: 12),
        OneButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The text of the tag.
- `tone`: The kind of tag: neutral, `accent` for something going on now, success, warning or danger.
- `icon`: An icon before the text.

API: [OneTag](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneTag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
