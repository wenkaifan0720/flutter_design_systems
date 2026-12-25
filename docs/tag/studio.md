# Tag in Studio

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/studio.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/studio.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/studio.md) for a state of the whole page.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Label a draft

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioTag(Text(published ? 'Published' : 'Draft')),
        const SizedBox(height: 12),
        StudioButton(
          Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StudioApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: Its text.
- `tone`: How it reads.
- `style`: Its style, over StudioThemeData.tagStyle.

API: [StudioTag](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
