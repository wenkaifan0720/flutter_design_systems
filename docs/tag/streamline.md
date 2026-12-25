# Tag in Streamline

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/streamline.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/streamline.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/streamline.md) for a state of the whole page.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Label a draft

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineTag(
          label: published ? 'Published' : 'Draft',
          tone: published ? StreamlineTone.success : StreamlineTone.neutral,
        ),
        const SizedBox(height: 12),
        StreamlineButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The words printed on the lozenge.
- `tone`: A pilot lamp in the tone's glass before the words: neutral shows none.
- `icon`: An icon before the words, in the tone's ink, in place of the lamp.
- `onDeleted`: Shows a close key; called when it is pressed.

API: [StreamlineTag](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
