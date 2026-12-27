# Tag in Nothing OS

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/nothing.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/nothing.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/nothing.md) for a state of the whole page.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Label a draft

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingTag(
          label: Text(published ? 'Published' : 'Draft'),
          tone: published ? NothingTone.success : NothingTone.neutral,
        ),
        const SizedBox(height: 12),
        NothingButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The text of the tag.
- `tone`: The kind of tag: neutral, success, warning or danger.
- `icon`: An icon before the text.
- `active`: Whether something is going on now. An active tag is filled.

API: [NothingTag](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
